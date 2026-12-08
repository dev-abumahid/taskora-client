class PostSupportTicketResponse {
  final bool success;
  final int statusCode;
  final String message;
  final String id;
  final String timestamp;

  const PostSupportTicketResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.id,
    required this.timestamp,
  });

  factory PostSupportTicketResponse.fromJson(Map<String, dynamic> json) {
    // Actual response envelope:
    // { "success": true, "statusCode": 201, "message": "...",
    //   "data": { "id": "..." }, "timestamp": "..." }
    final data = json['data'] as Map<String, dynamic>;
    return PostSupportTicketResponse(
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      id: data['id'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
