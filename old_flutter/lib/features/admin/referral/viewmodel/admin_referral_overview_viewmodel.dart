import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/data/admin_referral_api_service.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/referral_overview_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/referral_revenue_report_model.dart';

class AdminReferralAnalyticsState {
  final ReferralOverviewModel? overview;
  final ReferralRevenueReportModel? revenueReport;
  final DateTime fromDate;
  final DateTime toDate;
  final bool isLoading;
  final String? error;

  const AdminReferralAnalyticsState({
    this.overview,
    this.revenueReport,
    required this.fromDate,
    required this.toDate,
    this.isLoading = false,
    this.error,
  });

  String get fromFormatted => DateFormat('yyyy-MM-dd').format(fromDate);
  String get toFormatted => DateFormat('yyyy-MM-dd').format(toDate);

  AdminReferralAnalyticsState copyWith({
    ReferralOverviewModel? overview,
    ReferralRevenueReportModel? revenueReport,
    DateTime? fromDate,
    DateTime? toDate,
    bool? isLoading,
    String? error,
  }) {
    return AdminReferralAnalyticsState(
      overview: overview ?? this.overview,
      revenueReport: revenueReport ?? this.revenueReport,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final adminReferralOverviewViewModelProvider =
    NotifierProvider<AdminReferralOverviewViewModel, AdminReferralAnalyticsState>(
  AdminReferralOverviewViewModel.new,
);

class AdminReferralOverviewViewModel extends Notifier<AdminReferralAnalyticsState> {
  @override
  AdminReferralAnalyticsState build() {
    final now = DateTime.now();
    Future.microtask(() => loadAnalytics());
    return AdminReferralAnalyticsState(
      fromDate: now.subtract(const Duration(days: 6)),
      toDate: now,
      isLoading: true,
    );
  }

  Future<void> setDateRange(DateTime from, DateTime to) async {
    state = state.copyWith(fromDate: from, toDate: to);
    await loadAnalytics();
  }

  Future<void> setPreset(int days) async {
    final to = DateTime.now();
    final from = to.subtract(Duration(days: days - 1));
    await setDateRange(from, to);
  }

  Future<void> loadAnalytics() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final api = ref.read(adminReferralApiServiceProvider);
      final fromStr = state.fromFormatted;
      final toStr = state.toFormatted;

      final overviewFuture = api.getReferralOverview(from: fromStr, to: toStr);
      final revenueFuture = api.getReferralRevenueReport(from: fromStr, to: toStr);

      final overview = await overviewFuture;
      final revenueReport = await revenueFuture;

      state = state.copyWith(
        overview: overview,
        revenueReport: revenueReport,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}
