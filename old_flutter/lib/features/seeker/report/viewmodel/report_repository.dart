import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/model/get_reportable_provider_list/get_reportable_provider_list_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/model/get_reportable_provider_list/get_reportable_provider_list_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/model/post_submit_report/post_submit_report_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/model/post_submit_report/post_submit_report_response.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(),
);

class ReportRepository {
  Future<GetReportableUsersListResponse> getReportableProviders({
    required GetReportableUsersListRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.reportableUsers,
        queryParameters: request.toJson(),
      );

      debugPrint('Get Reportable Providers Success: ${response.data}');

      return GetReportableUsersListResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getReportableProviders): $e');
      rethrow;
    }
  }

  Future<PostSubmitReportResponse> submitReport({
    required PostSubmitReportRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.report,
        data: request.toBodyJson(),
      );

      debugPrint('Submit Report Success: ${response.data}');

      return PostSubmitReportResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (submitReport): $e');
      rethrow;
    }
  }
}
