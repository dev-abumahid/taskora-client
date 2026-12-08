import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_providers_list/get_providers_list_response_data.dart';

class GetProvidersListResponseModel {
  final GetProvidersListResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetProvidersListResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetProvidersListResponseModel.fromJson(Map<String, dynamic> json) {
    return GetProvidersListResponseModel(
      data: GetProvidersListResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
