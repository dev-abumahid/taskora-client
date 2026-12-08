import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_dashboard_summary/get_dashboard_summary_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_job_overview_charts/get_job_overview_charts_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_job_overview_charts/get_job_overview_charts_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_monthly_revenue_charts/get_monthly_revenue_charts_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_monthly_revenue_charts/get_monthly_revenue_charts_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_recent_activity_list/get_recent_activity_list_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_recent_activity_list/get_recent_activity_list_response.dart';

final adminDashboardRepositoryProvider = Provider<AdminDashboardRepository>(
  (ref) => AdminDashboardRepository(),
);

class AdminDashboardRepository {
  /// Fetch the overarching dashboard metrics card summaries
  Future<GetDashboardSummaryResponse> fetchDashboardSummary() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminDashboardSummary,
      );

      debugPrint('Fetch Dashboard Summary Success: ${response.data}');

      return GetDashboardSummaryResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchDashboardSummary): $e');
      rethrow;
    }
  }

  Future<GetMonthlyRevenueChartsResponse> fetchMonthlyRevenueCharts({
    required GetMonthlyRevenueChartsRequest queryParameters,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminRevenueChart,
        queryParameters: queryParameters.toBodyJson(),
      );

      debugPrint('Fetch Monthly Revenue Charts Success: ${response.data}');

      return GetMonthlyRevenueChartsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchMonthlyRevenueCharts): $e');
      rethrow;
    }
  }

  Future<GetJobOverviewChartsResponse> fetchJobOverviewCharts({
    required GetJobOverviewChartsRequest queryParameters,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminJobChart,
        queryParameters: queryParameters.toBodyJson(),
      );

      debugPrint('Fetch Job Overview Charts Success: ${response.data}');

      return GetJobOverviewChartsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchJobOverviewCharts): $e');
      rethrow;
    }
  }

  /// Fetch the latest platform feeds/audit track items
  Future<GetRecentActivityListResponse> fetchRecentActivityList({
    required GetRecentActivityListRequest queryParameters,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminAuditLog,
        queryParameters: queryParameters.toJson(),
      );

      debugPrint('Fetch Recent Activity Success: ${response.data}');

      return GetRecentActivityListResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchRecentActivityList): $e');
      rethrow;
    }
  }
}
