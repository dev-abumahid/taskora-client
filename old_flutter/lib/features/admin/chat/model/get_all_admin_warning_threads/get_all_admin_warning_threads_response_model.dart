import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_admin_warning_threads/get_all_admin_warning_threads_response_data.dart';

class GetAllAdminWarningThreadsResponseModel {
  final GetAllAdminWarningThreadsResponseData? data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetAllAdminWarningThreadsResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetAllAdminWarningThreadsResponseModel.fromJson(
    Map<String, dynamic> json,
  ) => GetAllAdminWarningThreadsResponseModel(
    data: GetAllAdminWarningThreadsResponseData.fromJson(json['data']),
    success: json['success'] as bool,
    statusCode: json['statusCode'] as int,
    message: json['message'] as String,
    timestamp: json['timestamp'] as String,
  );
}
