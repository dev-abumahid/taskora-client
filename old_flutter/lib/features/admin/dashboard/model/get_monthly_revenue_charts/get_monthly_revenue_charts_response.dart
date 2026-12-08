import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_monthly_revenue_charts/get_monthly_revenue_charts_response_data.dart';

class GetMonthlyRevenueChartsResponse {
  final GetMonthlyRevenueChartsResponseData data;
  final bool success;
  final int statusCode;
  final String message;
  final String timestamp;

  const GetMonthlyRevenueChartsResponse({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
  });

  factory GetMonthlyRevenueChartsResponse.fromJson(Map<String, dynamic> json) {
    return GetMonthlyRevenueChartsResponse(
      data: GetMonthlyRevenueChartsResponseData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
    );
  }
}
