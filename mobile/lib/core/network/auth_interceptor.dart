import 'package:dio/dio.dart';
import '../storage/secure_storage_service.dart';

/// Interceptor that attaches the Bearer token to authenticated requests
/// and handles session expiration triggers.
class AuthInterceptor extends Interceptor {
  final SecureStorageService _storageService;
  final void Function()? _onSessionExpired;

  AuthInterceptor({
    required SecureStorageService storageService,
    void Function()? onSessionExpired,
  })  : _storageService = storageService,
        _onSessionExpired = onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Public auth endpoints don't need token
    final path = options.path;
    final isAuthRoute = path.startsWith('/api/auth/');

    if (!isAuthRoute) {
      final token = await _storageService.getToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept'] = 'application/json';

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      final path = err.requestOptions.path;
      // If 401 occurs on protected endpoints, trigger session expiration
      if (!path.startsWith('/api/auth/login') && !path.startsWith('/api/auth/register')) {
        _onSessionExpired?.call();
      }
    }
    return handler.next(err);
  }
}
