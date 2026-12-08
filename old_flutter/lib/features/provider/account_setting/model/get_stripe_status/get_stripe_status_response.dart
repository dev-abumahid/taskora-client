import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_stripe_status/get_stripe_status_response_data.dart';

class GetStripeStatusResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetStripeStatusResponseData? data;
  final String? timestamp;

  GetStripeStatusResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetStripeStatusResponse.fromJson(Map<String, dynamic> json) {
    return GetStripeStatusResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetStripeStatusResponseData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
