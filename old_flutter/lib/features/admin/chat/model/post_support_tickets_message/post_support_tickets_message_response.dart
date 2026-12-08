import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_support_tickets_message/post_support_tickets_message_response_data.dart';

class PostSupportTicketsMessageResponse {
  final PostSupportTickersMessageResponseData? data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PostSupportTicketsMessageResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PostSupportTicketsMessageResponse.fromJson(
    Map<String, dynamic> json,
  ) => PostSupportTicketsMessageResponse(
    data: PostSupportTickersMessageResponseData.fromJson(json['data']),
    success: json['success'] as bool,
    statusCode: json['statusCode'] as int,
    message: json['message'] as String,
    timestamp: json['timestamp'] as String,
  );
}
