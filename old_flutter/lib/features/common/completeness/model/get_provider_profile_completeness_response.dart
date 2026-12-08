import 'package:service_marketplace_au_frontend/features/common/completeness/model/get_provider_profile_completeness_response_data.dart';

class GetProviderProfileCompletenessResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetProviderProfileCompletenessResponseData? data;
  final String? timestamp;

  GetProviderProfileCompletenessResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetProviderProfileCompletenessResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetProviderProfileCompletenessResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetProviderProfileCompletenessResponseData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }
}
