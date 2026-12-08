import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_dashboard_summary/get_dashboard_summary_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_job_overview_charts/get_job_overview_charts_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_job_overview_charts/get_job_overview_charts_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_monthly_revenue_charts/get_monthly_revenue_charts_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_monthly_revenue_charts/get_monthly_revenue_charts_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_recent_activity_list/get_recent_activity_list_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_recent_activity_list/get_recent_activity_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/viewmodel/admin_dashboard_repository.dart';

// =========================================================================
// UI RECENT ACTIVITY PAGINATION STATE MODEL
// =========================================================================
class RecentActivityPaginationState {
  final List<RecentActivityItem> items;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final GetRecentActivityListRequest currentFilters;

  const RecentActivityPaginationState({
    required this.items,
    required this.currentPage,
    required this.hasReachedMax,
    required this.currentFilters,
    this.isLoadingMore = false,
  });

  RecentActivityPaginationState copyWith({
    List<RecentActivityItem>? items,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
    GetRecentActivityListRequest? currentFilters,
  }) {
    return RecentActivityPaginationState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentFilters: currentFilters ?? this.currentFilters,
    );
  }
}

// =========================================================================
// RIVERPOD 3.x PROVIDERS DEFINITIONS
// =========================================================================

/// 1. Admin Dashboard Metrics Summary Provider
final dashboardSummaryViewModelProvider =
    AsyncNotifierProvider<
      DashboardSummaryViewModel,
      GetDashboardSummaryResponseData?
    >(DashboardSummaryViewModel.new);

/// 2. Monthly Revenue Chart Provider (No more .family parameter checking)
final monthlyRevenueChartViewModelProvider =
    AsyncNotifierProvider<
      MonthlyRevenueChartViewModel,
      GetMonthlyRevenueChartsResponseData?
    >(MonthlyRevenueChartViewModel.new);

/// 3. Jobs Overview Chart Provider (No more .family parameter checking)
final jobOverviewChartViewModelProvider =
    AsyncNotifierProvider<
      JobOverviewChartViewModel,
      GetJobOverviewChartsResponseData?
    >(JobOverviewChartViewModel.new);

/// 4. Paginated Recent Activity List Notifier
final paginatedRecentActivityViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      PaginatedRecentActivityViewModel,
      RecentActivityPaginationState
    >(() => PaginatedRecentActivityViewModel());

// =========================================================================
// VIEWMODELS / NOTIFIERS
// =========================================================================

class DashboardSummaryViewModel
    extends AsyncNotifier<GetDashboardSummaryResponseData?> {
  @override
  Future<GetDashboardSummaryResponseData?> build() async {
    return _fetchSummary();
  }

  Future<GetDashboardSummaryResponseData?> _fetchSummary() async {
    final repo = ref.read(adminDashboardRepositoryProvider);
    final res = await repo.fetchDashboardSummary();
    return res.data;
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    final newState = await AsyncValue.guard(() => _fetchSummary());
    if (!ref.mounted) return;
    state = newState;
  }
}

class MonthlyRevenueChartViewModel
    extends AsyncNotifier<GetMonthlyRevenueChartsResponseData?> {
  int _selectedYear = DateTime.now().year;

  int get selectedYear => _selectedYear;

  @override
  Future<GetMonthlyRevenueChartsResponseData?> build() async {
    return _fetchDataForYear(_selectedYear);
  }

  Future<GetMonthlyRevenueChartsResponseData?> _fetchDataForYear(
    int year,
  ) async {
    final repo = ref.read(adminDashboardRepositoryProvider);
    final request = GetMonthlyRevenueChartsRequest(year: year);
    final res = await repo.fetchMonthlyRevenueCharts(queryParameters: request);
    return res.data;
  }

  /// Call this from your dropdown to update data dynamically
  Future<void> changeYear(int newYear) async {
    if (_selectedYear == newYear) return;
    _selectedYear = newYear;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchDataForYear(_selectedYear));
  }
}

class JobOverviewChartViewModel
    extends AsyncNotifier<GetJobOverviewChartsResponseData?> {
  int _selectedYear = DateTime.now().year;

  int get selectedYear => _selectedYear;

  @override
  Future<GetJobOverviewChartsResponseData?> build() async {
    return _fetchDataForYear(_selectedYear);
  }

  Future<GetJobOverviewChartsResponseData?> _fetchDataForYear(int year) async {
    final repo = ref.read(adminDashboardRepositoryProvider);
    final request = GetJobOverviewChartsRequest(year: year);
    final res = await repo.fetchJobOverviewCharts(queryParameters: request);
    return res.data;
  }

  /// Call this from your dropdown to update data dynamically
  Future<void> changeYear(int newYear) async {
    if (_selectedYear == newYear) return;
    _selectedYear = newYear;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchDataForYear(_selectedYear));
  }
}

class PaginatedRecentActivityViewModel
    extends AsyncNotifier<RecentActivityPaginationState> {
  @override
  Future<RecentActivityPaginationState> build() async {
    final initialFilters = GetRecentActivityListRequest(
      page: 1,
      limit: AppConstants.defaultLimitSize,
    );
    return _fetchActivityPage(initialFilters);
  }

  Future<RecentActivityPaginationState> _fetchActivityPage(
    GetRecentActivityListRequest filters,
  ) async {
    final repo = ref.read(adminDashboardRepositoryProvider);
    final response = await repo.fetchRecentActivityList(
      queryParameters: filters,
    );
    final data = response.data;

    return RecentActivityPaginationState(
      items: data.items,
      currentPage: data.page,
      hasReachedMax: data.page >= data.totalPages || data.items.isEmpty,
      currentFilters: filters,
    );
  }

  Future<void> fetchNextPage() async {
    final currentState = state.value;
    if (currentState == null ||
        currentState.hasReachedMax ||
        currentState.isLoadingMore) {
      return;
    }

    state = AsyncValue.data(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = currentState.currentPage + 1;
      final nextFilters = currentState.currentFilters.copyWith(page: nextPage);

      final nextPageState = await _fetchActivityPage(nextFilters);

      if (!ref.mounted) return;

      state = AsyncValue.data(
        RecentActivityPaginationState(
          items: [...currentState.items, ...nextPageState.items],
          currentPage: nextPageState.currentPage,
          hasReachedMax: nextPageState.hasReachedMax,
          isLoadingMore: false,
          currentFilters: nextFilters,
        ),
      );
    } catch (e, st) {
      if (!ref.mounted) return;
      state = AsyncValue.data(currentState.copyWith(isLoadingMore: false));
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh({GetRecentActivityListRequest? customFilters}) async {
    state = const AsyncValue.loading();

    final targetFilters =
        customFilters ??
        const GetRecentActivityListRequest(
          page: 1,
          limit: AppConstants.defaultLimitSize,
        );
    final newState = await AsyncValue.guard(
      () => _fetchActivityPage(targetFilters),
    );

    if (!ref.mounted) return;
    state = newState;
  }
}
