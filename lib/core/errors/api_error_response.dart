final class ApiErrorResponse {
  const ApiErrorResponse({
    required this.code,
    required this.message,
    required this.details,
  });

  final String code;
  final String message;
  final Map<String, dynamic> details;

  factory ApiErrorResponse.fromJson(Map<String, dynamic> json) {
    final error = json['error'] as Map<String, dynamic>;
    final details = error['details'];

    return ApiErrorResponse(
      code: error['code'] as String,
      message: error['message'] as String,
      details: details is Map
          ? Map<String, dynamic>.from(details)
          : const {},
    );
  }
}
