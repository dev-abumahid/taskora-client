import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_wt_message_count/get_wt_message_count_response_data.dart';

class GetWtMessageCountResponseModel {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetWtMessageCountResponseData? data;
  final String? timestamp;

  GetWtMessageCountResponseModel({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetWtMessageCountResponseModel.fromJson(Map<String, dynamic> json) {
    return GetWtMessageCountResponseModel(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetWtMessageCountResponseData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
