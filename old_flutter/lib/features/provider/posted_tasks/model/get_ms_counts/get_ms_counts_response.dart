import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_ms_counts/get_ms_counts_response_data.dart';

class GetMsCountsResponse {
  final GetMsCountsResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetMsCountsResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetMsCountsResponse.fromJson(Map<String, dynamic> json) {
    return GetMsCountsResponse(
      data: GetMsCountsResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
