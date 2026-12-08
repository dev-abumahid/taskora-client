import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_certifications_list/get_certifications_list_response_data.dart';

class GetCertificationsListResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final List<GetCertificationsListResponseData>? data;
  final String? timestamp;

  GetCertificationsListResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetCertificationsListResponse.fromJson(Map<String, dynamic> json) {
    return GetCertificationsListResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? (json['data'] as List)
                .map((i) => GetCertificationsListResponseData.fromJson(i))
                .toList()
          : null,
      timestamp: json['timestamp'],
    );
  }
}
