import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.type});

  final String message;
  final int? statusCode;
  final DioExceptionType? type;

  bool get isCancelled => type == DioExceptionType.cancel;

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;

    final message = switch (error.type) {
      // Timeout
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout =>
        'The request timed out. Please try again.',

      // Connection
      DioExceptionType.connectionError =>
        'Unable to connect. Please check your internet connection.',

      // Certificate
      DioExceptionType.badCertificate =>
        'Unable to establish a secure connection.',

      // Server response
      DioExceptionType.badResponse => _getStatusMessage(statusCode),

      // Cancellation
      DioExceptionType.cancel => 'The request was cancelled.',

      // Unknown
      DioExceptionType.unknown => 'Something went wrong. Please try again.',
    };

    return ApiException(
      message: message,
      statusCode: statusCode,
      type: error.type,
    );
  }

  static String _getStatusMessage(int? statusCode) {
    return switch (statusCode) {
      400 => 'Invalid request.',
      401 => 'Please sign in to continue.',
      403 => 'You do not have permission to perform this action.',
      404 => 'The requested resource was not found.',
      408 => 'The request timed out.',
      409 => 'A conflict occurred. Please try again.',
      422 => 'Please check the information you entered.',
      429 => 'Too many requests. Please try again later.',
      500 => 'Something went wrong on the server.',
      502 => 'The server received an invalid response.',
      503 => 'The service is temporarily unavailable.',
      504 => 'The server took too long to respond.',
      _ => 'Unable to complete your request.',
    };
  }

  @override
  String toString() => message;
}
