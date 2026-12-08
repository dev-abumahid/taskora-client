import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/model/get_reportable_provider_list/get_reportable_provider_list_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/model/get_reportable_provider_list/get_reportable_provider_list_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/model/post_submit_report/post_submit_report_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/model/post_submit_report/post_submit_report_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/viewmodel/report_repository.dart';

/// ViewModel for report actions
final reportViewModelProvider =
    AsyncNotifierProvider.autoDispose<ReportViewModel, void>(
      ReportViewModel.new,
    );

/// Provider for fetching reportable users
final reportableUsersProvider =
    FutureProvider.family<
      GetReportableUsersListResponse,
      GetReportableUsersListRequest
    >((ref, request) async {
      return ref
          .watch(reportRepositoryProvider)
          .getReportableProviders(request: request);
    });

class ReportViewModel extends AsyncNotifier<void> {
  /// Initialize synchronously to avoid the initial AsyncLoading state
  /// which triggers success listeners prematurely.
  @override
  void build() {
    return;
  }

  /// Submit a report
  Future<PostSubmitReportResponse?> submitReport({
    required PostSubmitReportRequest request,
  }) async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard<PostSubmitReportResponse>(
      () => ref.read(reportRepositoryProvider).submitReport(request: request),
    );

    if (result.hasError) {
      state = AsyncError(result.error!, result.stackTrace!);
      return null;
    }

    state = const AsyncData(null);
    return result.value;
  }
}
