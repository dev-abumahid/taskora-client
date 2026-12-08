import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_job_overview_charts/get_job_overview_charts_response_data.dart';

class GetJobOverviewChartsResponse {
  final GetJobOverviewChartsResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetJobOverviewChartsResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetJobOverviewChartsResponse.fromJson(Map<String, dynamic> json) {
    return GetJobOverviewChartsResponse(
      data: GetJobOverviewChartsResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
