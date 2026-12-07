import 'package:dio/dio.dart';

enum ApiErrorType {
  connectionTimeout,
  sendTimeout,
  receiveTimeout,
  transformTimeout,
  connection,
  badResponse,
  cancelled,
  unknown,
}

final class ApiException implements Exception {
  const ApiException({
    required this.message,
    required this.type,
    this.statusCode,
  });

  final String message;
  final ApiErrorType type;
  final int? statusCode;

  factory ApiException.fromDio(DioException exception) {
    final statusCode = exception.response?.statusCode;

    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
        return ApiException(
          message: 'Connection to the server timed out.',
          type: ApiErrorType.connectionTimeout,
          statusCode: statusCode,
        );

      case DioExceptionType.sendTimeout:
        return ApiException(
          message: 'Sending the request timed out.',
          type: ApiErrorType.sendTimeout,
          statusCode: statusCode,
        );

      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: 'Receiving the server response timed out.',
          type: ApiErrorType.receiveTimeout,
          statusCode: statusCode,
        );

      case DioExceptionType.transformTimeout:
        return ApiException(
          message: 'Processing the server response timed out.',
          type: ApiErrorType.transformTimeout,
          statusCode: statusCode,
        );

      case DioExceptionType.connectionError:
        return ApiException(
          message: 'Unable to connect to the internet or server.',
          type: ApiErrorType.connection,
          statusCode: statusCode,
        );

      case DioExceptionType.badResponse:
        return ApiException(
          message: 'The server returned an error response.',
          type: ApiErrorType.badResponse,
          statusCode: statusCode,
        );

      case DioExceptionType.cancel:
        return ApiException(
          message: 'The request was cancelled.',
          type: ApiErrorType.cancelled,
          statusCode: statusCode,
        );

      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return ApiException(
          message: 'An unexpected network error occurred.',
          type: ApiErrorType.unknown,
          statusCode: statusCode,
        );
    }
  }

  @override
  String toString() => message;
}
