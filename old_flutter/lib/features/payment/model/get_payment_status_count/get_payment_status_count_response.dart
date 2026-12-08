import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_status_count/get_payment_status_count_response_data.dart';

class GetPaymentStatusCountResponse {
  final GetPaymentStatusCountResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetPaymentStatusCountResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetPaymentStatusCountResponse.fromJson(Map<String, dynamic> json) {
    return GetPaymentStatusCountResponse(
      data: GetPaymentStatusCountResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
