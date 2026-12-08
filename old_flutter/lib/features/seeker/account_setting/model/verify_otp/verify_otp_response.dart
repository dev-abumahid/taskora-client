class VerifyOtpResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final bool phoneVerified;
  final String? timestamp;

  VerifyOtpResponse({
    this.success,
    this.statusCode,
    this.message,
    required this.phoneVerified,
    this.timestamp,
  });

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      phoneVerified: json['data']['phoneVerified'] as bool,
      timestamp: json['timestamp'],
    );
  }
}
