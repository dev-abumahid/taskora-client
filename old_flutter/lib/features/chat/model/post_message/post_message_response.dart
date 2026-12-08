import 'package:service_marketplace_au_frontend/features/chat/model/post_message/post_message_response_data.dart';

class PostMessagesResponse {
  final PostMessageResponseData? data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PostMessagesResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PostMessagesResponse.fromJson(Map<String, dynamic> json) =>
      PostMessagesResponse(
        data: PostMessageResponseData.fromJson(json['data']),
        success: json['success'] as bool,
        statusCode: json['statusCode'] as int,
        message: json['message'] as String,
        timestamp: json['timestamp'] as String,
      );
}
