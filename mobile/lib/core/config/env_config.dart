import 'dart:io';
import 'package:flutter/foundation.dart';

/// Environment configuration for Nearmart Mobile.
///
/// Supports automatic emulator/device host resolution as well as compile-time
/// overrides via `--dart-define=API_URL=https://...`
class EnvConfig {
  EnvConfig._();

  /// Default API base URL passed via dart-define, or resolved based on runtime platform.
  static String get apiBaseUrl {
    const definedUrl = String.fromEnvironment('API_URL');
    if (definedUrl.isNotEmpty) {
      return definedUrl.replaceAll(RegExp(r'/+$'), '');
    }

    if (kIsWeb) {
      return 'http://localhost:8080';
    }

    // Android emulator host address mapping to host machine localhost
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8080';
    }

    // iOS Simulator or macOS / desktop localhost
    return 'http://localhost:8080';
  }

  /// Converts the HTTP base URL to an RFC6455 WebSocket base URL.
  static String get wsBaseUrl {
    const definedWsUrl = String.fromEnvironment('WS_URL');
    if (definedWsUrl.isNotEmpty) {
      return definedWsUrl.replaceAll(RegExp(r'/+$'), '');
    }

    final http = apiBaseUrl;
    if (http.startsWith('https://')) {
      return http.replaceFirst('https://', 'wss://');
    }
    return http.replaceFirst('http://', 'ws://');
  }

  /// Connection timeout duration
  static const Duration connectTimeout = Duration(seconds: 15);

  /// Receive timeout duration
  static const Duration receiveTimeout = Duration(seconds: 15);
}
