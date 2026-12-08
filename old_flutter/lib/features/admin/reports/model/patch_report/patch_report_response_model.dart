import 'package:service_marketplace_au_frontend/features/admin/reports/model/patch_report/patch_report_response_data.dart';

class PatchReportResponse {
  final PatchReportData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const PatchReportResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory PatchReportResponse.fromJson(Map<String, dynamic> json) {
    return PatchReportResponse(
      data: PatchReportData.fromJson(json['data'] as Map<String, dynamic>),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
