import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_recent_activity_list/get_recent_activity_list_response_data.dart';

class GetRecentActivityListResponse {
  final GetRecentActivityListResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetRecentActivityListResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetRecentActivityListResponse.fromJson(Map<String, dynamic> json) {
    return GetRecentActivityListResponse(
      data: GetRecentActivityListResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
