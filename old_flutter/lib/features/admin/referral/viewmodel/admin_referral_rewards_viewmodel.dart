import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/data/admin_referral_api_service.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_reward_model.dart';

class AdminReferralRewardsState {
  final bool isLoading;
  final String? error;
  final List<AdminReferralRewardItemModel> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  // Filters
  final String? selectedProgram; // null, 'provider', 'seeker'
  final String? selectedStatus; // null, 'pending', 'on_hold', etc.
  final String? selectedRewardType; // null, 'provider_registration_reward', etc.
  final DateTime? fromDate;
  final DateTime? toDate;
  final String searchQuery;

  const AdminReferralRewardsState({
    this.isLoading = false,
    this.error,
    this.items = const [],
    this.total = 0,
    this.page = 1,
    this.limit = 10,
    this.totalPages = 1,
    this.selectedProgram,
    this.selectedStatus,
    this.selectedRewardType,
    this.fromDate,
    this.toDate,
    this.searchQuery = '',
  });

  bool get hasActiveFilters =>
      (selectedProgram != null && selectedProgram != '--') ||
      (selectedStatus != null && selectedStatus != '--') ||
      (selectedRewardType != null && selectedRewardType != '--') ||
      fromDate != null ||
      toDate != null ||
      searchQuery.trim().isNotEmpty;

  List<AdminReferralRewardItemModel> get filteredItems {
    if (searchQuery.trim().isEmpty) return items;
    final q = searchQuery.trim().toLowerCase();
    return items.where((item) {
      final email = item.user?.email.toLowerCase() ?? '';
      final refCode = item.user?.referralCode?.toLowerCase() ?? '';
      final id = item.id.toLowerCase();
      final type = item.rewardType.toLowerCase();
      return email.contains(q) ||
          refCode.contains(q) ||
          id.contains(q) ||
          type.contains(q);
    }).toList();
  }

  AdminReferralRewardsState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    List<AdminReferralRewardItemModel>? items,
    int? total,
    int? page,
    int? limit,
    int? totalPages,
    String? selectedProgram,
    bool clearProgram = false,
    String? selectedStatus,
    bool clearStatus = false,
    String? selectedRewardType,
    bool clearRewardType = false,
    DateTime? fromDate,
    bool clearFromDate = false,
    DateTime? toDate,
    bool clearToDate = false,
    String? searchQuery,
  }) {
    return AdminReferralRewardsState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      items: items ?? this.items,
      total: total ?? this.total,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      totalPages: totalPages ?? this.totalPages,
      selectedProgram:
          clearProgram ? null : (selectedProgram ?? this.selectedProgram),
      selectedStatus:
          clearStatus ? null : (selectedStatus ?? this.selectedStatus),
      selectedRewardType: clearRewardType
          ? null
          : (selectedRewardType ?? this.selectedRewardType),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final adminReferralRewardsViewModelProvider =
    NotifierProvider<AdminReferralRewardsViewModel, AdminReferralRewardsState>(
  AdminReferralRewardsViewModel.new,
);

class AdminReferralRewardsViewModel
    extends Notifier<AdminReferralRewardsState> {
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  AdminReferralRewardsState build() {
    Future.microtask(() => loadRewards());
    return const AdminReferralRewardsState(isLoading: true);
  }

  Future<void> loadRewards({int? page, int? limit}) async {
    final currentPage = page ?? state.page;
    final currentLimit = limit ?? state.limit;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final fromStr = state.fromDate != null
          ? _dateFormat.format(state.fromDate!)
          : null;
      final toStr =
          state.toDate != null ? _dateFormat.format(state.toDate!) : null;

      final api = ref.read(adminReferralApiServiceProvider);
      final response = await api.getRewards(
        page: currentPage,
        limit: currentLimit,
        program: state.selectedProgram,
        status: state.selectedStatus,
        rewardType: state.selectedRewardType,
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
      debugPrint('AdminReferralRewardsViewModel.loadRewards error: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void setPage(int page) {
    if (page == state.page || page < 1 || page > state.totalPages) return;
    loadRewards(page: page);
  }

  void setLimit(int limit) {
    if (limit == state.limit) return;
    loadRewards(page: 1, limit: limit);
  }

  void setProgram(String? program) {
    final val = (program == null || program == '--') ? null : program;
    state = state.copyWith(
      selectedProgram: val,
      clearProgram: val == null,
    );
    loadRewards(page: 1);
  }

  void setStatus(String? status) {
    final val = (status == null || status == '--') ? null : status;
    state = state.copyWith(
      selectedStatus: val,
      clearStatus: val == null,
    );
    loadRewards(page: 1);
  }

  void setRewardType(String? rewardType) {
    final val = (rewardType == null || rewardType == '--') ? null : rewardType;
    state = state.copyWith(
      selectedRewardType: val,
      clearRewardType: val == null,
    );
    loadRewards(page: 1);
  }

  void setDateRange(DateTime? from, DateTime? to) {
    state = state.copyWith(
      fromDate: from,
      toDate: to,
      clearFromDate: from == null,
      clearToDate: to == null,
    );
    loadRewards(page: 1);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearFilters() {
    state = state.copyWith(
      clearProgram: true,
      clearStatus: true,
      clearRewardType: true,
      clearFromDate: true,
      clearToDate: true,
      searchQuery: '',
    );
    loadRewards(page: 1);
  }

  Future<AdminRewardDetailModel?> fetchRewardDetail(String id) async {
    try {
      final api = ref.read(adminReferralApiServiceProvider);
      return await api.getRewardById(id);
    } catch (e) {
      debugPrint('fetchRewardDetail error: $e');
      rethrow;
    }
  }

  Future<void> holdReward(String id, {required String reason}) async {
    try {
      final api = ref.read(adminReferralApiServiceProvider);
      await api.holdReward(id, reason: reason);
      await loadRewards();
    } catch (e) {
      debugPrint('holdReward error: $e');
      rethrow;
    }
  }

  Future<void> approveReward(String id, {String? reason}) async {
    try {
      final api = ref.read(adminReferralApiServiceProvider);
      await api.approveReward(id, reason: reason);
      await loadRewards();
    } catch (e) {
      debugPrint('approveReward error: $e');
      rethrow;
    }
  }

  Future<void> rejectReward(String id, {required String reason}) async {
    try {
      final api = ref.read(adminReferralApiServiceProvider);
      await api.rejectReward(id, reason: reason);
      await loadRewards();
    } catch (e) {
      debugPrint('rejectReward error: $e');
      rethrow;
    }
  }

  Future<void> adjustUserWallet({
    required String userId,
    required String walletType,
    required String direction,
    required String balanceBucket,
    required double amount,
    required String reason,
  }) async {
    try {
      final api = ref.read(adminReferralApiServiceProvider);
      await api.adjustWallet(
        userId: userId,
        walletType: walletType,
        direction: direction,
        balanceBucket: balanceBucket,
        amount: amount,
        reason: reason,
      );
      await loadRewards();
    } catch (e) {
      debugPrint('adjustUserWallet error: $e');
      rethrow;
    }
  }
}
