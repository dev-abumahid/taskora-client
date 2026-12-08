import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_professional_details/get_professional_details_response_data.dart';

class GetProfessionalDetailsResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetProfessionalDetailsResponseData? data;
  final String? timestamp;

  GetProfessionalDetailsResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetProfessionalDetailsResponse.fromJson(Map<String, dynamic> json) {
    return GetProfessionalDetailsResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetProfessionalDetailsResponseData.fromJson(
              json['data'] as Map<String, dynamic>,
            )
          : null,
      timestamp: json['timestamp'],
    );
  }
}
