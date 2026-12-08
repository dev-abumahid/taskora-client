import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_providers_detail/get_providers_detail_response_data.dart';

class GetProvidersDetailResponseModel {
  final GetProvidersDetailResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetProvidersDetailResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetProvidersDetailResponseModel.fromJson(Map<String, dynamic> json) {
    return GetProvidersDetailResponseModel(
      data: GetProvidersDetailResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
