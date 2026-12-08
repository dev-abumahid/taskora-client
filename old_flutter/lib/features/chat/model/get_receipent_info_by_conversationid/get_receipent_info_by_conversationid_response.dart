import 'get_receipent_info_by_conversationid_response_data.dart';

class GetReceipentInfoByConversationidResponse {
  final GetReceipentInfoByConversationidResponseData? data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetReceipentInfoByConversationidResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetReceipentInfoByConversationidResponse.fromJson(
    Map<String, dynamic> json,
  ) => GetReceipentInfoByConversationidResponse(
    data: json['data'] == null
        ? null
        : GetReceipentInfoByConversationidResponseData.fromJson(
            json['data'] as Map<String, dynamic>,
          ),
    success: json['success'] as bool,
    statusCode: json['statusCode'] as int,
    message: json['message'] as String,
    timestamp: json['timestamp'] as String,
  );
}
