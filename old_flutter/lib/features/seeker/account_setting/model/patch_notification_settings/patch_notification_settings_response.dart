import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_notification_settings/patch_notification_settings_response_data.dart';

class PatchNotificationSettingsResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final PatchNotificationSettingsResponseData? data;
  final String? timestamp;

  PatchNotificationSettingsResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory PatchNotificationSettingsResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return PatchNotificationSettingsResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? PatchNotificationSettingsResponseData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
