import 'package:service_marketplace_au_frontend/features/admin/reports/model/get_report_detail/get_report_detail_response_data.dart';

class GetReportDetailResponse {
  final ReportDetailData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetReportDetailResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetReportDetailResponse.fromJson(Map<String, dynamic> json) {
    return GetReportDetailResponse(
      data: ReportDetailData.fromJson(json['data'] as Map<String, dynamic>),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
