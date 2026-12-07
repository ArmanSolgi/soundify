final class RegisterResponse {
  const RegisterResponse({
    this.message,
    this.userId,
    this.verificationRequired,
  });

  final String? message;
  final int? userId;
  final bool? verificationRequired;

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      message: json['message'] as String?,
      userId: json['user_id'] as int?,
      verificationRequired: json['verification_required'] as bool?,
    );
  }
}
