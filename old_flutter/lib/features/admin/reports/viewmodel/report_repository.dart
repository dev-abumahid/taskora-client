import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_wt_message_export/get_wt_message_export_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/get_report_list/get_report_list_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/get_report_list/get_report_list_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/get_report_detail/get_report_detail_request_model.dart'
    as detail_request;
import 'package:service_marketplace_au_frontend/features/admin/reports/model/get_report_detail/get_report_detail_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/patch_report/patch_report_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/patch_report/patch_report_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/post_warn_user/post_warn_user_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/post_warn_user/post_warn_user_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/post_suspend_user/post_suspend_user_request_model.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/post_suspend_user/post_suspend_user_response_model.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(),
);

class ReportRepository {
  /// Fetch list of reports with filters and pagination
  Future<GetReportListResponse> fetchReports(
    GetReportListRequest filters,
  ) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminReports,
        queryParameters: filters.toJson(),
      );

      debugPrint('Fetch Reports Success: ${response.data}');

      return GetReportListResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchReports): $e');
      rethrow;
    }
  }

  /// Fetch report details by ID
  Future<GetReportDetailResponse> fetchReportDetail(
    detail_request.GetReportListRequest request,
  ) async {
    try {
      final response = await ApiClient.instance.get(
        '${AppEndpoints.adminReports}/${request.id}',
      );

      debugPrint('Fetch Report Detail Success: ${response.data}');

      return GetReportDetailResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchReportDetail): $e');
      rethrow;
    }
  }

  /// Warn a user based on a report
  Future<PostWarnUserResponse> warnUser(PostWarnUserRequest request) async {
    try {
      final response = await ApiClient.instance.post(
        '${AppEndpoints.adminReports}/${request.id}/warn',
        data: request.toJson(),
      );

      debugPrint('Warn User Success: ${response.data}');

      return PostWarnUserResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (warnUser): $e');
      rethrow;
    }
  }

  /// Suspend a user based on a report
  Future<PostSuspendUserResponse> suspendUser(
    PostSuspendUserRequest request,
  ) async {
    try {
      final response = await ApiClient.instance.post(
        '${AppEndpoints.adminReports}/${request.id}/suspend',
        data: request.toJson(),
      );

      debugPrint('Suspend User Success: ${response.data}');

      return PostSuspendUserResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (suspendUser): $e');
      rethrow;
    }
  }

  // ✅ GET export warning thread messages
  Future<Uint8List> exportWarningThreadMessages(
    GetWtMessageExportRequestModel request,
  ) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.adminWarningThreadsExport.replaceAll('{id}', request.id),
    );
    final base64String = response.data['data']['data'] as String;
    return base64Decode(base64String);
  }

  Future<PatchReportResponse> updateReport(PatchReportRequest request) async {
    try {
      final response = await ApiClient.instance.patch(
        '${AppEndpoints.adminReports}/${request.id}',
        data: request.toJson(),
      );

      debugPrint('Update Report Success: ${response.data}');

      return PatchReportResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (updateReport): $e');
      rethrow;
    }
  }
}
