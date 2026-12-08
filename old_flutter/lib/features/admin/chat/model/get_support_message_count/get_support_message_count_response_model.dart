import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_support_message_count/get_support_message_count_response_data.dart';

class GetSupportMessageCountResponseModel {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetSupportMessageCountData? data;
  final String? timestamp;

  GetSupportMessageCountResponseModel({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetSupportMessageCountResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetSupportMessageCountResponseModel(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetSupportMessageCountData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
