import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure token and session state manager using encrypted device storage.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(resetOnError: true),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  static const String _keyToken = 'auth_token';
  static const String _keyUser = 'auth_user';

  /// Persist the JWT authentication token.
  Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  /// Retrieve the JWT authentication token.
  Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  /// Delete the persisted authentication token.
  Future<void> deleteToken() async {
    await _storage.delete(key: _keyToken);
  }

  /// Persist user profile and identity metadata.
  Future<void> saveUser(Map<String, dynamic> userMap) async {
    await _storage.write(key: _keyUser, value: jsonEncode(userMap));
  }

  /// Retrieve the cached user metadata.
  Future<Map<String, dynamic>?> getUser() async {
    final raw = await _storage.read(key: _keyUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Clear all stored credentials and session data on logout.
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}

/// Global provider for the SecureStorageService.
final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});
