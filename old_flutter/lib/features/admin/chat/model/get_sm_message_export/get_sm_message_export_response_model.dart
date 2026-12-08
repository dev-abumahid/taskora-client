import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_sm_message_export/get_sm_message_export_response_data.dart';

class GetSmMessageExportResponseModel {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetSmMessageExportResponseData? data;
  final String? timestamp;

  GetSmMessageExportResponseModel({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetSmMessageExportResponseModel.fromJson(Map<String, dynamic> json) {
    return GetSmMessageExportResponseModel(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetSmMessageExportResponseData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
