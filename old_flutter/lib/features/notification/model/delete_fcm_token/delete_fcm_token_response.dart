class DeleteFcmTokenResponse {
  final bool completed;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const DeleteFcmTokenResponse({
    required this.completed,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory DeleteFcmTokenResponse.fromJson(Map<String, dynamic> json) {
    return DeleteFcmTokenResponse(
      completed: json['data']['completed'] as bool,
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
