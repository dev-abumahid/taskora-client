class PostBankDetailsResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final Map<String, dynamic>? data;
  final String? timestamp;

  PostBankDetailsResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory PostBankDetailsResponse.fromJson(Map<String, dynamic> json) {
    return PostBankDetailsResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'],
      timestamp: json['timestamp'],
    );
  }
}
