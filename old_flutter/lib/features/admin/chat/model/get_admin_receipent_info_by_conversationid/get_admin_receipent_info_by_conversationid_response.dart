import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_response_data.dart';

class GetAdminReceipentInfoByConversationidResponse {
  final GetAdminReceipentInfoByConversationidResponseData? data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetAdminReceipentInfoByConversationidResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetAdminReceipentInfoByConversationidResponse.fromJson(
    Map<String, dynamic> json,
  ) => GetAdminReceipentInfoByConversationidResponse(
    data: json['data'] == null
        ? null
        : GetAdminReceipentInfoByConversationidResponseData.fromJson(
            json['data'] as Map<String, dynamic>,
          ),
    success: json['success'] as bool,
    statusCode: json['statusCode'] as int,
    message: json['message'] as String,
    timestamp: json['timestamp'] as String,
  );
}
