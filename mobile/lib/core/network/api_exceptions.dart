import 'package:dio/dio.dart';

/// Base exception class for all network and backend API errors.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, String>? fieldErrors;

  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors,
  });

  @override
  String toString() {
    if (fieldErrors != null && fieldErrors!.isNotEmpty) {
      final details = fieldErrors!.entries.map((e) => '${e.key}: ${e.value}').join(', ');
      return '$message ($details)';
    }
    return message;
  }

  /// Parses a DioException and extracts the backend's structured error message.
  factory ApiException.fromDioException(DioException dioException) {
    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException('Connection timed out. Please check your network.');
      case DioExceptionType.connectionError:
        return const NetworkException('Unable to reach server. Please ensure the backend is running.');
      case DioExceptionType.badResponse:
        final response = dioException.response;
        final statusCode = response?.statusCode;
        final data = response?.data;

        String errorMessage = 'Unexpected server error ($statusCode)';
        Map<String, String>? fields;

        if (data is Map<String, dynamic>) {
          if (data['error'] is String) {
            errorMessage = data['error'] as String;
          } else if (data['message'] is String) {
            errorMessage = data['message'] as String;
          }

          if (data['fieldErrors'] is Map<String, dynamic>) {
            fields = (data['fieldErrors'] as Map<String, dynamic>).map(
              (key, value) => MapEntry(key, value.toString()),
            );
          }
        } else if (data is String && data.isNotEmpty) {
          errorMessage = data;
        }

        switch (statusCode) {
          case 400:
            return BadRequestException(errorMessage, fieldErrors: fields);
          case 401:
            return UnauthorizedException(errorMessage);
          case 403:
            return ForbiddenException(errorMessage);
          case 404:
            return NotFoundException(errorMessage);
          case 409:
            return ConflictException(errorMessage);
          case 500:
          case 502:
          case 503:
            return ServerException(errorMessage, statusCode: statusCode);
          default:
            return ApiException(message: errorMessage, statusCode: statusCode);
        }
      case DioExceptionType.cancel:
        return const ApiException(message: 'Request was cancelled.');
      default:
        return ApiException(message: dioException.message ?? 'An unexpected network error occurred.');
    }
  }
}

class NetworkException extends ApiException {
  const NetworkException(String message) : super(message: message, statusCode: null);
}

class BadRequestException extends ApiException {
  const BadRequestException(String message, {Map<String, String>? fieldErrors})
      : super(message: message, statusCode: 400, fieldErrors: fieldErrors);
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException(String message) : super(message: message, statusCode: 401);
}

class ForbiddenException extends ApiException {
  const ForbiddenException(String message) : super(message: message, statusCode: 403);
}

class NotFoundException extends ApiException {
  const NotFoundException(String message) : super(message: message, statusCode: 404);
}

class ConflictException extends ApiException {
  const ConflictException(String message) : super(message: message, statusCode: 409);
}

class ServerException extends ApiException {
  const ServerException(String message, {int? statusCode = 500})
      : super(message: message, statusCode: statusCode);
}
