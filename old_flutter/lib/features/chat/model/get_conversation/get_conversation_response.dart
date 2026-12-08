import 'package:service_marketplace_au_frontend/features/chat/model/get_conversation/get_conversation_response_data.dart';

class GetConversationResponse {
  final GetConversationResponseData? data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetConversationResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetConversationResponse.fromJson(Map<String, dynamic> json) =>
      GetConversationResponse(
        data: GetConversationResponseData.fromJson(json['data']),
        success: json['success'] as bool,
        statusCode: json['statusCode'] as int,
        message: json['message'] as String,
        timestamp: json['timestamp'] as String,
      );
}
