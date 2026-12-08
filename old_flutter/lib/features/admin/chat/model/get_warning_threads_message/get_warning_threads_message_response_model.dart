import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_warning_threads_message/get_warning_threads_message_response_data.dart';

/* 
{"success":true,"statusCode":200,"message":"No data
found","data":{"items":[],"total":0,"page":1,"limit":10,"totalPages":0},"timestamp":"2026-04-16T10:40:30.152Z"}
*/

class GetWarningThreadsMessageResponseModel {
  final GetWarningThreadsMessageResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetWarningThreadsMessageResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetWarningThreadsMessageResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetWarningThreadsMessageResponseModel(
      data: GetWarningThreadsMessageResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
