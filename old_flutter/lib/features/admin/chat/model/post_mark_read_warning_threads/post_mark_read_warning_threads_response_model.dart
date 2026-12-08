class PostMarkReadWarningThreadsResponseModel {
  final Map<String, dynamic>? data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PostMarkReadWarningThreadsResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PostMarkReadWarningThreadsResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return PostMarkReadWarningThreadsResponseModel(
      data: json['data'] as Map<String, dynamic>?,
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
