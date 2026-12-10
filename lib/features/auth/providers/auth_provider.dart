// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/login_request.dart';
import '../models/login_response.dart';
import '../repository/auth_repository.dart';

// State class [Holds everything the login UI needs to know]

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final bool needsOtp;
  final String? errorMessage;
  final LoginResponse? loginResponse;

  AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.needsOtp = false,
    this.errorMessage,
    this.loginResponse,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    bool? needsOtp,
    String? errorMessage,
    LoginResponse? loginResponse,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      needsOtp: needsOtp ?? this.needsOtp,
      errorMessage: errorMessage,
      loginResponse: loginResponse ?? this.loginResponse,
    );
  }
}

// Notifier class performs action and provides new AuthState values
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;

  AuthNotifier(this._authRepository) : super(AuthState());

  Future<void> checkStatus() async {
    final loggedIn = await _authRepository.isLoggedIn();
    state = state.copyWith(isAuthenticated: loggedIn);
  }

  Future<String> getSavedServerUrl() {
    return _authRepository.getSavedServerUrl();
  }

  Future<void> login({
    required String serverUrl,
    required String username,
    required String password,
    String? otp,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _authRepository.login(
        serverUrl: serverUrl,
        request: LoginRequest(username: username, password: password, otp: otp),
      );
      if (response.errorCode == '0') {
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          needsOtp: false,
          loginResponse: response,
        );
      } else if (response.errorCode == '3') {
        state = state.copyWith(
          isLoading: false,
          errorMessage: response.message ?? 'Please enter OTP',
          needsOtp: true,
          loginResponse: response,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: response.message ?? 'Login failed',

          loginResponse: response,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    state = AuthState();
  }
}

// Explicit type breaks the provider cycle:
// authProvider -> authRepositoryProvider -> dioClientProvider -> authProvider
final StateNotifierProvider<AuthNotifier, AuthState> authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
      final authRepository = ref.watch(authRepositoryProvider);
      return AuthNotifier(authRepository);
    });
