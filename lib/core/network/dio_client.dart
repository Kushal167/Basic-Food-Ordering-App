// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:io';

import 'package:basic/features/orders/providers/order_provider.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/menu/providers/menu_provider.dart';

import '../../features/tables/providers/tables_provider.dart';
import '../constants/api_endpoints.dart';
import '../storage/server_url_manager.dart';
import '../storage/token_manager.dart';
import '../utils/session_handler.dart';

class DioClient {
  final ServerUrlManager _serverUrlManager;
  final TokenManager _tokenManager;

  /// Called once when the server tells us the session has expired.
  final void Function()? onSessionExpired;

  late final Dio dio;

  DioClient({
    ServerUrlManager? serverUrlManager,
    TokenManager? tokenManager,
    this.onSessionExpired,
  }) : // initializer list
       _serverUrlManager = serverUrlManager ?? ServerUrlManager(),
       _tokenManager = tokenManager ?? TokenManager() {
    // flutter uses this to communicate with the backend
    dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(
          seconds: 10,
        ), // gives server upto 10 sec to establish connection
        receiveTimeout: const Duration(
          seconds: 30,
        ), // allows upto 30 sec to recieve response data from server
        headers: {
          'Content-Type': 'application/json', // we send JSON
          'Accept': 'application/json', // we accept JSON
        },
      ),
    );

    // Bypass SSL certificate errors for local LAN/dev POS servers
    (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();

      client.badCertificateCallback = (
        X509Certificate cert,
        String host,
        int port,
      ) => true;
      return client;
    };

    // Adding Interceptors
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Inject Dynamic Base Url if not already set
          if (options.baseUrl.isEmpty) {
            final serverUrl = await _serverUrlManager.getServerUrl();
            if (serverUrl.isNotEmpty) {
              options.baseUrl = serverUrl;
            }
          }

          // Inject JWT Token if available in outgoing request
          final token = await _tokenManager.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // Injecting Cookie in outgoing request if available
          final cookie = await _tokenManager.getCookie();
          if (cookie != null && cookie.isNotEmpty) {
            options.headers['Cookie'] = cookie;
          }
          return handler.next(options);
        },

        // after the response arrives from the backend
        onResponse: (response, handler) async {
          // Server may answer HTTP 200 with status_code 401 inside the body.
          // toString() makes this work whether it is '401' or 401.
          final expired =
              response.data is Map &&
              response.data['status_code']?.toString() == '401' &&
              !_isLoginRequest(response.requestOptions);

          if (expired) {
            await _tokenManager.clearAuth();
            onSessionExpired?.call();

            // Reject so repositories don't parse an error body as real data
            return handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                response: response,
                type: DioExceptionType.badResponse,
              ),
            );
          }
          return handler.next(response);
        },

        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401 &&
              !_isLoginRequest(error.requestOptions)) {
            await _tokenManager.clearAuth();
            onSessionExpired?.call();
          }
          return handler.next(error);
        },
      ),
    );

    // prints the exact JSON sent and returned in debug console
    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }

  /// A wrong password on the login screen must NOT be treated as
  /// "session expired".
  bool _isLoginRequest(RequestOptions options) =>
      options.path.contains(ApiEndpoints.login);
}

//=================================
// Riverpod Global Providers
//=================================

final serverUrlManagerProvider = Provider<ServerUrlManager>((ref) {
  return ServerUrlManager();
});

final tokenManagerProvider = Provider<TokenManager>((ref) {
  return TokenManager();
});

final Provider<DioClient> dioClientProvider = Provider<DioClient>((ref) {
  final serverUrlManager = ref.watch(serverUrlManagerProvider);
  final tokenManager = ref.watch(tokenManagerProvider);

  return DioClient(
    serverUrlManager: serverUrlManager,
    tokenManager: tokenManager,
    onSessionExpired: () {
      // Ignore stray failures if the user is already logged out
      // (e.g. a second request failing after the first one handled it).
      if (!ref.read(authProvider).isAuthenticated) return;

      SessionHandler.onSessionExpired(
        onConfirmed: () async {
          // Clears token/cookie and resets AuthState -> AuthGate shows LoginScreen
          await ref.read(authProvider.notifier).logout();

          // Wipe the previous user's data
          ref.invalidate(orderProvider);
          ref.invalidate(menuProvider);
          ref.invalidate(tablesProvider);
        },
      );
    },
  );
});
