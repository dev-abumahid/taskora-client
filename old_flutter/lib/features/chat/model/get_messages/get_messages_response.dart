import 'package:service_marketplace_au_frontend/features/chat/model/get_messages/get_messages_response_data.dart';

class GetMessagesResponse {
  final GetMessagesResponseData? data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetMessagesResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetMessagesResponse.fromJson(Map<String, dynamic> json) =>
      GetMessagesResponse(
        data: GetMessagesResponseData.fromJson(json['data']),
        success: json['success'] as bool,
        statusCode: json['statusCode'] as int,
        message: json['message'] as String,
        timestamp: json['timestamp'] as String,
      );
}
