import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/send_otp/send_otp_response_data.dart';

class SendOtpResponse {
  final bool success;
  final int statusCode;
  final String message;
  final SendOtpResponseData data;
  final String timestamp;

  SendOtpResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpResponse(
      success: json['success'] as bool? ?? false,
      statusCode: json['statusCode'] as int? ?? 0,
      message: json['message'] as String? ?? '',
      data: SendOtpResponseData.fromJson(json['data'] as Map<String, dynamic>),
      timestamp: json['timestamp'] as String? ?? '',
    );
  }
}
