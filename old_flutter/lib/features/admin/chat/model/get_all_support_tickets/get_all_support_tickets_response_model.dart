import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_response_data.dart';

class GetAllSupportTicketsResponseModel {
  final GetAllSupportTicketsResponseData? data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetAllSupportTicketsResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetAllSupportTicketsResponseModel.fromJson(
    Map<String, dynamic> json,
  ) => GetAllSupportTicketsResponseModel(
    data: GetAllSupportTicketsResponseData.fromJson(json['data']),
    success: json['success'] as bool,
    statusCode: json['statusCode'] as int,
    message: json['message'] as String,
    timestamp: json['timestamp'] as String,
  );
}
