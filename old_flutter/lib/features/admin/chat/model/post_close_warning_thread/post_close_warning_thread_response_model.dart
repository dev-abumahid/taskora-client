class PostCloseWarningThreadResponseModel {
  final bool? success;
  final int? statusCode;
  final String? message;
  final Map<String, dynamic>? data;
  final String? timestamp;

  PostCloseWarningThreadResponseModel({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory PostCloseWarningThreadResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return PostCloseWarningThreadResponseModel(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] as Map<String, dynamic>?,
      timestamp: json['timestamp'],
    );
  }
}
