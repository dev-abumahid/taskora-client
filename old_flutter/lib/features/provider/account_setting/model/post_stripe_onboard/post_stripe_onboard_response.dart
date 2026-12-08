import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_stripe_onboard/post_stripe_onboard_response_data.dart';

class PostStripeOnboardResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final PostStripeOnboardResponseData? data;
  final String? timestamp;

  PostStripeOnboardResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory PostStripeOnboardResponse.fromJson(Map<String, dynamic> json) {
    return PostStripeOnboardResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? PostStripeOnboardResponseData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
