final class OtpRequestResponse {
  const OtpRequestResponse({
    this.message,
    this.expiresIn,
    this.resendAfter,
  });

  final String? message;
  final int? expiresIn;
  final int? resendAfter;

  factory OtpRequestResponse.fromJson(Map<String, dynamic> json) {
    return OtpRequestResponse(
      message: json['message'] as String?,
      expiresIn: json['expires_in'] as int?,
      resendAfter: json['resend_after'] as int?,
    );
  }
}
