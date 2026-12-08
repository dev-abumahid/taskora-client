import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_seekers_detail/get_seekers_detail_response_data.dart';

class GetSeekersDetailResponseModel {
  final GetSeekersDetailResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetSeekersDetailResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetSeekersDetailResponseModel.fromJson(Map<String, dynamic> json) {
    return GetSeekersDetailResponseModel(
      data: GetSeekersDetailResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
