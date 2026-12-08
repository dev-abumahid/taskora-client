class DeleteCardResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final Map<String, dynamic>? data;
  final String? timestamp;

  DeleteCardResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory DeleteCardResponse.fromJson(Map<String, dynamic> json) {
    return DeleteCardResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] as Map<String, dynamic>?,
      timestamp: json['timestamp'],
    );
  }
}
