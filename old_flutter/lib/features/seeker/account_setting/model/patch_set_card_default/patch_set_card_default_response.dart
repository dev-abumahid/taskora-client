class PatchSetCardDefaultResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final Map<String, dynamic>? data; // Data might be empty or a confirmation
  final String? timestamp;

  PatchSetCardDefaultResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory PatchSetCardDefaultResponse.fromJson(Map<String, dynamic> json) {
    return PatchSetCardDefaultResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] as Map<String, dynamic>?,
      timestamp: json['timestamp'],
    );
  }
}
