import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_wt_message_export/get_wt_message_export_response_data.dart';

class GetWtMessageExportResponseModel {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetWtMessageExportResponseData? data;
  final String? timestamp;

  GetWtMessageExportResponseModel({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetWtMessageExportResponseModel.fromJson(Map<String, dynamic> json) {
    return GetWtMessageExportResponseModel(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetWtMessageExportResponseData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
