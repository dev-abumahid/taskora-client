import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_payment_checkout/post_payment_checkout_response_data.dart';

class PostPaymentCheckoutResponse {
  final PostPaymentCheckoutResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PostPaymentCheckoutResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PostPaymentCheckoutResponse.fromJson(Map<String, dynamic> json) {
    return PostPaymentCheckoutResponse(
      data: PostPaymentCheckoutResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
