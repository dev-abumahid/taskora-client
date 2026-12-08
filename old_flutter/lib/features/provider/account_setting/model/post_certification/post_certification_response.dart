class PostCertificationResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final Map<String, dynamic>? data;
  final String? timestamp;

  PostCertificationResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory PostCertificationResponse.fromJson(Map<String, dynamic> json) {
    return PostCertificationResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'],
      timestamp: json['timestamp'],
    );
  }
}
