import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_notification_settings/get_notification_settings_response_data.dart';

class GetNotificationSettingsResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetNotificationSettingsResponseData? data;
  final String? timestamp;

  GetNotificationSettingsResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetNotificationSettingsResponse.fromJson(Map<String, dynamic> json) {
    return GetNotificationSettingsResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetNotificationSettingsResponseData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
