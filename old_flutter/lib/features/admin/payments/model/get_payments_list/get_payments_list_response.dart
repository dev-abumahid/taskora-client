import 'package:service_marketplace_au_frontend/features/admin/payments/model/get_payments_list/get_payments_list_response_data.dart';

class GetPaymentsListResponse {
  final GetPaymentsListResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetPaymentsListResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetPaymentsListResponse.fromJson(Map<String, dynamic> json) {
    return GetPaymentsListResponse(
      data: GetPaymentsListResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
