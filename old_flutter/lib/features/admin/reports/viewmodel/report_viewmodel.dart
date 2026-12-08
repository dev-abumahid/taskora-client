import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/patch_report/patch_report_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/patch_report/patch_report_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/viewmodel/report_repository.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/get_report_list/get_report_list_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/get_report_detail/get_report_detail_request_model.dart'
    as detail_request;
import 'package:service_marketplace_au_frontend/features/admin/reports/model/get_report_detail/get_report_detail_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/post_warn_user/post_warn_user_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/post_warn_user/post_warn_user_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/post_suspend_user/post_suspend_user_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/post_suspend_user/post_suspend_user_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/get_report_list/get_report_list_response_data.dart';

final reportPageViewModelProvider =
    AsyncNotifierProvider<ReportPageViewModel, GetReportListResponseData?>(
      ReportPageViewModel.new,
    );

GetReportListRequest _reportFilters = GetReportListRequest(
  limit: AppConstants.defaultLimitSize,
  status: "pending",
);

class ReportPageViewModel extends AsyncNotifier<GetReportListResponseData?> {
  @override
  Future<GetReportListResponseData?> build() async {
    return fetchReports();
  }

  /// Fetch list of reports with filters and pagination
  Future<GetReportListResponseData?> fetchReports() async {
    final repo = ref.read(reportRepositoryProvider);
    final res = await repo.fetchReports(_reportFilters);
    return res.data;
  }

  Future<void> updateReportFilters({
    int? page,
    int? limit,
    String? sortBy,
    String? order,
    String? search,
    String? status,
    String? reporterRole,
    int? month,
    int? year,
  }) async {
    _reportFilters = _reportFilters.copyWith(
      page: page,
      limit: limit,
      sortBy: sortBy,
      order: order,
      search: search != null ? () => search : null,
      status: status != null ? () => status : null,
      reporterRole: reporterRole != null ? () => reporterRole : null,
      month: month,
      year: year,
    );
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => fetchReports());
  }

  Future<void> resetFilters() async {
    _reportFilters = GetReportListRequest(
      limit: AppConstants.defaultLimitSize,
      status: "pending",
    );
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => fetchReports());
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(() => fetchReports());
  }

  Future<GetReportDetailResponse> fetchReportDetail(String reportID) async {
    final repo = ref.read(reportRepositoryProvider);
    final request = detail_request.GetReportListRequest(id: reportID);
    final res = await repo.fetchReportDetail(request);
    return res;
  }

  Future<PostWarnUserResponse> warnUser(
    String reportID,
    String warningMessage,
  ) async {
    final repo = ref.read(reportRepositoryProvider);
    final request = PostWarnUserRequest(
      id: reportID,
      warningMessage: warningMessage,
    );
    final res = await repo.warnUser(request);
    // Optionally refresh the reports list after a successful action
    state = await AsyncValue.guard(() => fetchReports());
    return res;
  }

  Future<PostSuspendUserResponse> suspendUser(
    String reportID,
    String suspensionReason,
  ) async {
    final repo = ref.read(reportRepositoryProvider);
    final request = PostSuspendUserRequest(
      id: reportID,
      suspensionReason: suspensionReason,
    );
    final res = await repo.suspendUser(request);
    // Optionally refresh the reports list after a successful action
    state = await AsyncValue.guard(() => fetchReports());

    return res;
  }

  Future<PatchReportResponse> updateReport(
    String reportID,
    String status,
    String dismissedReason,
  ) async {
    final repo = ref.read(reportRepositoryProvider);
    final request = PatchReportRequest(
      id: reportID,
      status: status,

      dismissedRsason: dismissedReason,
    );
    final res = await repo.updateReport(request);

    // Optionally refresh the reports list after a successful action
    state = await AsyncValue.guard(() => fetchReports());

    return res;
  }
}
