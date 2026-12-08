import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_seekers_list/get_seekers_list_response_data.dart';

class GetSeekersListResponseModel {
  final GetSeekersListResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetSeekersListResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetSeekersListResponseModel.fromJson(Map<String, dynamic> json) {
    return GetSeekersListResponseModel(
      data: GetSeekersListResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
