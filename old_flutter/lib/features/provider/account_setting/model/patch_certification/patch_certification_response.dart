class PatchCertificationResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final Map<String, dynamic>? data;
  final String? timestamp;

  PatchCertificationResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory PatchCertificationResponse.fromJson(Map<String, dynamic> json) {
    return PatchCertificationResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'],
      timestamp: json['timestamp'],
    );
  }
}
