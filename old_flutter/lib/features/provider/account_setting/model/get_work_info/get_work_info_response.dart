import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_work_info/get_work_info_response_data.dart';

class GetWorkInfoResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetWorkInfoResponseData? data;
  final String? timestamp;

  GetWorkInfoResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetWorkInfoResponse.fromJson(Map<String, dynamic> json) {
    return GetWorkInfoResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetWorkInfoResponseData.fromJson(
              json['data'] as Map<String, dynamic>,
            )
          : null,
      timestamp: json['timestamp'],
    );
  }
}
