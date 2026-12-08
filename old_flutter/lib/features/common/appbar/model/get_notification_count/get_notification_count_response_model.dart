import 'package:service_marketplace_au_frontend/features/common/appbar/model/get_notification_count/get_notification_count_response_data.dart';

class GetNotificationCountResponseModel {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetNotificationCountData? data;
  final String? timestamp;

  GetNotificationCountResponseModel({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetNotificationCountResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetNotificationCountResponseModel(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetNotificationCountData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
