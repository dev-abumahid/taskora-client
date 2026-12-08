import 'package:service_marketplace_au_frontend/features/common/appbar/model/get_message_count/get_message_count_response_data.dart';

class GetMessageCountResponseModel {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetMessageCountData? data;
  final String? timestamp;

  GetMessageCountResponseModel({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetMessageCountResponseModel.fromJson(Map<String, dynamic> json) {
    return GetMessageCountResponseModel(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetMessageCountData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
