import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_rs_counts/get_rs_counts_response_data.dart';

class GetRsCountsResponse {
  final GetRsCountsResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetRsCountsResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetRsCountsResponse.fromJson(Map<String, dynamic> json) {
    return GetRsCountsResponse(
      data: GetRsCountsResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
