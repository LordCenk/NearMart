import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import 'models/auth_models.dart';

abstract class AuthRepository {
  Future<AuthResponse> login(LoginRequest request);
  Future<AuthResponse> register(RegisterRequest request);
  Future<OtpRequestResponse> requestOtp(String phoneNumber);
  Future<AuthResponse> verifyOtp(String phoneNumber, String code);
}

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient;

  AuthRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<AuthResponse> login(LoginRequest request) async {
    final response = await _apiClient.post(
      ApiEndpoints.login,
      data: request.toJson(),
    );
    return AuthResponse.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<AuthResponse> register(RegisterRequest request) async {
    final response = await _apiClient.post(
      ApiEndpoints.register,
      data: request.toJson(),
    );
    return AuthResponse.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<OtpRequestResponse> requestOtp(String phoneNumber) async {
    final response = await _apiClient.post(
      ApiEndpoints.otpRequest,
      data: OtpRequestRequest(phoneNumber: phoneNumber).toJson(),
    );
    return OtpRequestResponse.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<AuthResponse> verifyOtp(String phoneNumber, String code) async {
    final response = await _apiClient.post(
      ApiEndpoints.otpVerify,
      data: OtpVerifyRequest(phoneNumber: phoneNumber, code: code).toJson(),
    );
    return AuthResponse.fromJson(response.data as Map<String, dynamic>);
  }
}

/// Global provider for AuthRepository.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRepositoryImpl(apiClient: apiClient);
});
