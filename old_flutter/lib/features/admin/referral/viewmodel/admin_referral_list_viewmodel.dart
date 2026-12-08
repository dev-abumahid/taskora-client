import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/data/admin_referral_api_service.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_connection_model.dart';

class AdminReferralListState {
  final bool isLoading;
  final String? errorMessage;
  final List<AdminReferralItemModel> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final String programFilter; // '--', 'provider', 'seeker'
  final String statusFilter; // '--', 'registered', 'qualified', 'rejected', 'fraud_flagged'
  final String searchQuery;
  final DateTime? fromDate;
  final DateTime? toDate;

  const AdminReferralListState({
    this.isLoading = false,
    this.errorMessage,
    this.items = const [],
    this.total = 0,
    this.page = 1,
    this.limit = 10,
    this.totalPages = 1,
    this.programFilter = '--',
    this.statusFilter = '--',
    this.searchQuery = '',
    this.fromDate,
    this.toDate,
  });

  AdminReferralListState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    List<AdminReferralItemModel>? items,
    int? total,
    int? page,
    int? limit,
    int? totalPages,
    String? programFilter,
    String? statusFilter,
    String? searchQuery,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearDates = false,
  }) {
    return AdminReferralListState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      items: items ?? this.items,
      total: total ?? this.total,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      totalPages: totalPages ?? this.totalPages,
      programFilter: programFilter ?? this.programFilter,
      statusFilter: statusFilter ?? this.statusFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      fromDate: clearDates ? null : (fromDate ?? this.fromDate),
      toDate: clearDates ? null : (toDate ?? this.toDate),
    );
  }

  List<AdminReferralItemModel> get filteredItems {
    if (searchQuery.trim().isEmpty) return items;
    final q = searchQuery.trim().toLowerCase();
    return items.where((item) {
      final referrerEmail = item.referrer?.email.toLowerCase() ?? '';
      final referredEmail = item.referred?.email.toLowerCase() ?? '';
      final referrerName = item.referrer?.profile?.fullName.toLowerCase() ?? '';
      final referredName = item.referred?.profile?.fullName.toLowerCase() ?? '';
      final refCode = item.referralCode.toLowerCase();
      final id = item.id.toLowerCase();

      return referrerEmail.contains(q) ||
          referredEmail.contains(q) ||
          referrerName.contains(q) ||
          referredName.contains(q) ||
          refCode.contains(q) ||
          id.contains(q);
    }).toList();
  }
}

final adminReferralListViewModelProvider =
    NotifierProvider<AdminReferralListViewModel, AdminReferralListState>(
  AdminReferralListViewModel.new,
);

class AdminReferralListViewModel extends Notifier<AdminReferralListState> {
  final DateFormat _isoFormat = DateFormat('yyyy-MM-dd');

  @override
  AdminReferralListState build() {
    Future.microtask(() => loadReferrals());
    return const AdminReferralListState(isLoading: true);
  }

  AdminReferralApiService get _api => ref.read(adminReferralApiServiceProvider);

  Future<void> loadReferrals() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final fromStr =
          state.fromDate != null ? _isoFormat.format(state.fromDate!) : null;
      final toStr =
          state.toDate != null ? _isoFormat.format(state.toDate!) : null;

      final response = await _api.getReferrals(
        page: state.page,
        limit: state.limit,
        program: state.programFilter,
        status: state.statusFilter,
        search: state.searchQuery.isNotEmpty ? state.searchQuery : null,
        from: fromStr,
        to: toStr,
      );

      state = state.copyWith(
        isLoading: false,
        items: response.items,
        total: response.total,
        page: response.page,
        limit: response.limit,
        totalPages: response.totalPages,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  void setProgramFilter(String program) {
    if (state.programFilter == program) return;
    state = state.copyWith(programFilter: program, page: 1);
    loadReferrals();
  }

  void setStatusFilter(String status) {
    if (state.statusFilter == status) return;
    state = state.copyWith(statusFilter: status, page: 1);
    loadReferrals();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void submitSearch(String query) {
    state = state.copyWith(searchQuery: query, page: 1);
    loadReferrals();
  }

  void setDateRange(DateTime? from, DateTime? to) {
    state = state.copyWith(fromDate: from, toDate: to, page: 1);
    loadReferrals();
  }

  void clearDateRange() {
    state = state.copyWith(clearDates: true, page: 1);
    loadReferrals();
  }

  void setPage(int page) {
    if (page == state.page || page < 1) return;
    state = state.copyWith(page: page);
    loadReferrals();
  }

  void setLimit(int limit) {
    if (limit == state.limit) return;
    state = state.copyWith(limit: limit, page: 1);
    loadReferrals();
  }

  void resetFilters() {
    state = state.copyWith(
      programFilter: '--',
      statusFilter: '--',
      searchQuery: '',
      clearDates: true,
      page: 1,
    );
    loadReferrals();
  }
}
