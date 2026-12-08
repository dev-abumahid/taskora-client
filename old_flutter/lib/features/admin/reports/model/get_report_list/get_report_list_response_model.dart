import 'package:service_marketplace_au_frontend/features/admin/reports/model/get_report_list/get_report_list_response_data.dart';

class GetReportListResponse {
  final GetReportListResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetReportListResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetReportListResponse.fromJson(Map<String, dynamic> json) {
    return GetReportListResponse(
      data: GetReportListResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
