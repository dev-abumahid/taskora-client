import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_warning_threads_message/post_warning_threads_message_response_data.dart';

class PostWarningThreadsMessageResponse {
  final PostWarningThreadsMessageResponseData? data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PostWarningThreadsMessageResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PostWarningThreadsMessageResponse.fromJson(
    Map<String, dynamic> json,
  ) => PostWarningThreadsMessageResponse(
    data: PostWarningThreadsMessageResponseData.fromJson(json['data']),
    success: json['success'] as bool,
    statusCode: json['statusCode'] as int,
    message: json['message'] as String,
    timestamp: json['timestamp'] as String,
  );
}
