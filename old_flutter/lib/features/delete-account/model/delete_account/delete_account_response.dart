class DeleteAccountResponse {
  final bool completed;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const DeleteAccountResponse({
    required this.completed,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory DeleteAccountResponse.fromJson(Map<String, dynamic> json) {
    return DeleteAccountResponse(
      completed: json['data']['completed'] as bool,
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
