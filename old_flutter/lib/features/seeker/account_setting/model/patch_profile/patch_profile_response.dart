class PatchProfileResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final Map<String, dynamic>? data;
  final String? timestamp;

  PatchProfileResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory PatchProfileResponse.fromJson(Map<String, dynamic> json) {
    return PatchProfileResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] as Map<String, dynamic>?,
      timestamp: json['timestamp'],
    );
  }
}
