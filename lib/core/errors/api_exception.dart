import 'package:dio/dio.dart';

import 'api_error_response.dart';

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
    this.serverCode,
    this.details = const {},
  });

  final String message;
  final ApiErrorType type;
  final int? statusCode;
  final String? serverCode;
  final Map<String, dynamic> details;

  factory ApiException.fromDio(DioException exception) {
    ApiErrorResponse? serverError;
    final responseData = exception.response?.data;

    if (responseData is Map) {
      try {
        serverError = ApiErrorResponse.fromJson(
          Map<String, dynamic>.from(responseData),
        );
      } on FormatException {
        serverError = null;
      } on TypeError {
        serverError = null;
      }
    }

    ApiException createException(
      ApiErrorType type,
      String fallbackMessage,
    ) {
      return ApiException(
        message: serverError?.message ?? fallbackMessage,
        type: type,
        statusCode: exception.response?.statusCode,
        serverCode: serverError?.code,
        details: serverError?.details ?? const {},
      );
    }

    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
        return createException(
          ApiErrorType.connectionTimeout,
          'Connection to the server timed out.',
        );

      case DioExceptionType.sendTimeout:
        return createException(
          ApiErrorType.sendTimeout,
          'Sending the request timed out.',
        );

      case DioExceptionType.receiveTimeout:
        return createException(
          ApiErrorType.receiveTimeout,
          'Receiving the server response timed out.',
        );

      case DioExceptionType.transformTimeout:
        return createException(
          ApiErrorType.transformTimeout,
          'Processing the server response timed out.',
        );

      case DioExceptionType.connectionError:
        return createException(
          ApiErrorType.connection,
          'Unable to connect to the internet or server.',
        );

      case DioExceptionType.badResponse:
        return createException(
          ApiErrorType.badResponse,
          'The server returned an error response.',
        );

      case DioExceptionType.cancel:
        return createException(
          ApiErrorType.cancelled,
          'The request was cancelled.',
        );

      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return createException(
          ApiErrorType.unknown,
          'An unexpected network error occurred.',
        );
    }
  }

  @override
  String toString() => message;
}
