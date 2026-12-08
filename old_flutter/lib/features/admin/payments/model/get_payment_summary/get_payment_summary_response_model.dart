import 'package:service_marketplace_au_frontend/features/admin/payments/model/get_payment_summary/get_payment_summary_response_data.dart';

class GetPaymentSummaryResponse {
  final GetPaymentSummaryResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetPaymentSummaryResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetPaymentSummaryResponse.fromJson(Map<String, dynamic> json) {
    return GetPaymentSummaryResponse(
      data: GetPaymentSummaryResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
