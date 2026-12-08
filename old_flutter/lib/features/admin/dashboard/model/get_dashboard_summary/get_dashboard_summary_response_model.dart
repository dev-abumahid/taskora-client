import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_dashboard_summary/get_dashboard_summary_response_data.dart';

class GetDashboardSummaryResponse {
  final GetDashboardSummaryResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetDashboardSummaryResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetDashboardSummaryResponse.fromJson(Map<String, dynamic> json) {
    return GetDashboardSummaryResponse(
      data: GetDashboardSummaryResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
