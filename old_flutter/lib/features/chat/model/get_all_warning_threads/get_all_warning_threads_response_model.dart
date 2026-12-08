import 'package:service_marketplace_au_frontend/features/chat/model/get_all_warning_threads/get_all_warning_threads_response_data.dart';

class GetAllWarningThreadsResponseModel {
  final GetAllWarningThreadsResponseData? data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetAllWarningThreadsResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetAllWarningThreadsResponseModel.fromJson(
    Map<String, dynamic> json,
  ) => GetAllWarningThreadsResponseModel(
    data: GetAllWarningThreadsResponseData.fromJson(json['data']),
    success: json['success'] as bool,
    statusCode: json['statusCode'] as int,
    message: json['message'] as String,
    timestamp: json['timestamp'] as String,
  );
}
