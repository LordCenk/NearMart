import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_exceptions.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../data/auth_repository.dart';
import '../data/models/auth_models.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final AuthResponse? user;
  final String? errorMessage;
  final String? otpMessage;
  final String? lastOtp;
  final String? pendingPhoneNumber;

  const AuthState({
    required this.status,
    this.user,
    this.errorMessage,
    this.otpMessage,
    this.lastOtp,
    this.pendingPhoneNumber,
  });

  factory AuthState.initial() => const AuthState(status: AuthStatus.initial);

  AuthState copyWith({
    AuthStatus? status,
    AuthResponse? user,
    String? errorMessage,
    String? otpMessage,
    String? lastOtp,
    String? pendingPhoneNumber,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      otpMessage: otpMessage ?? this.otpMessage,
      lastOtp: lastOtp ?? this.lastOtp,
      pendingPhoneNumber: pendingPhoneNumber ?? this.pendingPhoneNumber,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final SecureStorageService _storage;

  AuthController({
    required AuthRepository repository,
    required SecureStorageService storage,
  })  : _repository = repository,
        _storage = storage,
        super(AuthState.initial()) {
    checkSession();
  }

  /// Restores session on app startup if a valid token is present.
  Future<void> checkSession() async {
    try {
      final token = await _storage.getToken();
      final userMap = await _storage.getUser();

      if (token != null && token.isNotEmpty && userMap != null) {
        final authResponse = AuthResponse.fromJson(userMap);
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: authResponse,
        );
        return;
      }
    } catch (_) {
      // In case of corrupt storage, gracefully fall back
    }
    state = state.copyWith(status: AuthStatus.unauthenticated);
  }

  /// Username & Password Login
  Future<bool> login(String username, String password) async {
    state = state.copyWith(status: AuthStatus.loading, clearError: true);
    try {
      final auth = await _repository.login(
        LoginRequest(username: username, password: password),
      );
      await _persistSession(auth);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: auth,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'An unexpected error occurred during login.',
      );
      return false;
    }
  }

  /// Registration
  Future<bool> register(RegisterRequest request) async {
    state = state.copyWith(status: AuthStatus.loading, clearError: true);
    try {
      final auth = await _repository.register(request);
      await _persistSession(auth);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: auth,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'An unexpected error occurred during registration.',
      );
      return false;
    }
  }

  /// Request OTP for phone login
  Future<bool> requestOtp(String phoneNumber) async {
    state = state.copyWith(status: AuthStatus.loading, clearError: true);
    try {
      final res = await _repository.requestOtp(phoneNumber);
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        otpMessage: res.message,
        lastOtp: res.otp,
        pendingPhoneNumber: phoneNumber,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Failed to send OTP. Please try again.',
      );
      return false;
    }
  }

  /// Verify OTP and authenticate
  Future<bool> verifyOtp(String code) async {
    final phone = state.pendingPhoneNumber;
    if (phone == null || phone.isEmpty) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Phone number not found. Please request a new OTP.',
      );
      return false;
    }

    state = state.copyWith(status: AuthStatus.loading, clearError: true);
    try {
      final auth = await _repository.verifyOtp(phone, code);
      await _persistSession(auth);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: auth,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Failed to verify OTP.',
      );
      return false;
    }
  }

  /// Logout and clear secure storage
  Future<void> logout() async {
    await _storage.clearAll();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> _persistSession(AuthResponse auth) async {
    await _storage.saveToken(auth.token);
    await _storage.saveUser(auth.toJson());
  }
}

/// Global provider for AuthController.
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final storage = ref.watch(secureStorageServiceProvider);
  return AuthController(repository: repository, storage: storage);
});
