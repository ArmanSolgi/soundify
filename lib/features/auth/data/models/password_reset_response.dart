final class PasswordResetResponse {
  const PasswordResetResponse({
    this.message,
    this.success,
  });

  final String? message;
  final bool? success;

  factory PasswordResetResponse.fromJson(Map<String, dynamic> json) {
    return PasswordResetResponse(
      message: json['message'] as String?,
      success: json['success'] as bool?,
    );
  }
}
