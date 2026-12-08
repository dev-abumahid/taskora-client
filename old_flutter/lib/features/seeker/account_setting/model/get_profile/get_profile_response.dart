import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_profile/get_profile_response_data.dart';

class GetProfileResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetProfileResponseData? data;
  final String? timestamp;

  GetProfileResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetProfileResponse.fromJson(Map<String, dynamic> json) {
    return GetProfileResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetProfileResponseData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'],
    );
  }

  bool isProfileComplete() => statusCode == 200 || statusCode == 201;
}
