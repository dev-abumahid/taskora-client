/* 
{"success":true,"statusCode":200,"message":"No data
found","data":{"items":[],"total":0,"page":1,"limit":10,"totalPages":0},"timestamp":"2026-04-16T10:40:30.152Z"}
*/

import 'package:service_marketplace_au_frontend/features/admin/notification/model/get_bid_notifications/notification_item.dart';

class GetBidNotificationsResponse {
  final GetBidNotificationResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetBidNotificationsResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetBidNotificationsResponse.fromJson(Map<String, dynamic> json) {
    return GetBidNotificationsResponse(
      data: GetBidNotificationResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
