// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/server_url_manager.dart';
import '../storage/token_manager.dart';

class DioClient {
  final ServerUrlManager _serverUrlManager;
  final TokenManager _tokenManager;
  late final Dio dio;

  DioClient({ServerUrlManager? serverUrlManager, TokenManager? tokenManager})
    : // initializer list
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
        onResponse: (response, handler) {
          // Detect 401 status code in response payload
          if (response.data is Map && response.data['status_code'] == '401') {
            _tokenManager.clearAuth();
          }
          return handler.next(response);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            await _tokenManager.clearAuth();
          }
          return handler.next(error);
        },
      ),
    );
  }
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

final dioClientProvider = Provider<DioClient>((ref) {
  final serverUrlManager = ref.watch(serverUrlManagerProvider);
  final tokenManager = ref.watch(tokenManagerProvider);
  return DioClient(
    serverUrlManager: serverUrlManager,
    tokenManager: tokenManager,
  );
});
