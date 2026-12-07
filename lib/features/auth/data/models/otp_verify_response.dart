final class OtpVerifyResponse {
  const OtpVerifyResponse({
    this.message,
    this.verified,
  });

  final String? message;
  final bool? verified;

  factory OtpVerifyResponse.fromJson(Map<String, dynamic> json) {
    return OtpVerifyResponse(
      message: json['message'] as String?,
      verified: json['verified'] as bool?,
    );
  }
}
