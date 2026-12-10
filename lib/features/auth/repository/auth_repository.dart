// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/storage/server_url_manager.dart';
import '../../../core/storage/token_manager.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';

class AuthRepository {
  final DioClient _dioClient;
  final TokenManager _tokenManager;
  final ServerUrlManager _serverUrlManager;

  AuthRepository({
    required DioClient dioClient,
    required TokenManager tokenManager,
    required ServerUrlManager serverUrlManager,
  }) : _dioClient = dioClient,
       _tokenManager = tokenManager,
       _serverUrlManager = serverUrlManager;

  Future<LoginResponse> login({
    required String serverUrl,
    required LoginRequest request,
  }) async {
    try {
      // saving the clean server URL
      await _serverUrlManager.setServerUrl(serverUrl);
      final cleanUrl = await _serverUrlManager.getServerUrl();

      // sending the POST request to the server and getting it's response
      final response = await _dioClient.dio.post(
        '$cleanUrl${ApiEndpoints.login}',
        data: request.toJson(),
      );

      // server response -> loginResponse  (convert)
      final loginData = LoginResponse.fromJson(response.data);

      // if login succeeds, save the JWT token & session cookie

      // Token saving
      final token = loginData.data?.jwtToken;
      if (loginData.errorCode == '0' && token != null && token.isNotEmpty) {
        await _tokenManager.saveToken(token);

        // Cookie saving
        final responseCookies = response.headers['set-cookie'];
        if (responseCookies != null && responseCookies.isNotEmpty) {
          final cookie = responseCookies.first.split(';').first;
          await _tokenManager.saveCookie(cookie);
        }
      }
      return loginData;
    } on DioException catch (e) {
      throw ApiErrorHandler.getErrorMessages(e);
    } catch (e) {
      throw 'Something went wrong: $e';
    }
  }

  // Logging out
  Future<void> logout() async {
    await _tokenManager.clearAuth();
  }

  // Checking if the user is logged in
  // To decide if the user should see the login screen or the homepage
  Future<bool> isLoggedIn() async {
    final token = await _tokenManager.getToken();
    return token != null && token.isNotEmpty;
  }

  // Returning server URL so that app can use it without asking url again
  Future<String> getSavedServerUrl() async {
    return _serverUrlManager.getServerUrl();
  }
}

// Explicit type breaks the provider cycle:
// authProvider -> authRepositoryProvider -> dioClientProvider -> authProvider
final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>((ref) {
      return AuthRepository(
        dioClient: ref.watch(dioClientProvider),
        tokenManager: ref.watch(tokenManagerProvider),
        serverUrlManager: ref.watch(serverUrlManagerProvider),
      );
    });
