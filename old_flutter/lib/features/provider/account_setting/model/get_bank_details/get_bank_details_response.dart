import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_bank_details/get_bank_details_response_data.dart';

class GetBankDetailsResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetBankDetailsResponseData? data;
  final String? timestamp;

  GetBankDetailsResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetBankDetailsResponse.fromJson(Map<String, dynamic> json) {
    return GetBankDetailsResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetBankDetailsResponseData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
