import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/data/admin_referral_api_service.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_fraud_flag_model.dart';

class AdminReferralFraudFlagsState {
  final bool isLoading;
  final bool isReviewing;
  final String? errorMessage;
  final List<AdminReferralFraudFlagItemModel> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final String statusFilter; // '--', 'open', 'cleared', 'confirmed'
  final String riskLevelFilter; // '--', 'low', 'medium', 'high', 'critical'
  final String searchQuery;

  const AdminReferralFraudFlagsState({
    this.isLoading = false,
    this.isReviewing = false,
    this.errorMessage,
    this.items = const [],
    this.total = 0,
    this.page = 1,
    this.limit = 10,
    this.totalPages = 1,
    this.statusFilter = '--',
    this.riskLevelFilter = '--',
    this.searchQuery = '',
  });

  AdminReferralFraudFlagsState copyWith({
    bool? isLoading,
    bool? isReviewing,
    String? errorMessage,
    bool clearError = false,
    List<AdminReferralFraudFlagItemModel>? items,
    int? total,
    int? page,
    int? limit,
    int? totalPages,
    String? statusFilter,
    String? riskLevelFilter,
    String? searchQuery,
  }) {
    return AdminReferralFraudFlagsState(
      isLoading: isLoading ?? this.isLoading,
      isReviewing: isReviewing ?? this.isReviewing,
      errorMessage:
          clearError ? null : (errorMessage ?? this.errorMessage),
      items: items ?? this.items,
      total: total ?? this.total,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      totalPages: totalPages ?? this.totalPages,
      statusFilter: statusFilter ?? this.statusFilter,
      riskLevelFilter: riskLevelFilter ?? this.riskLevelFilter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  List<AdminReferralFraudFlagItemModel> get filteredItems {
    if (searchQuery.trim().isEmpty) return items;
    final q = searchQuery.trim().toLowerCase();
    return items.where((item) {
      final userEmail = item.user?.email.toLowerCase() ?? '';
      final relatedUserEmail = item.relatedUser?.email.toLowerCase() ?? '';
      final userRef = item.user?.referralCode?.toLowerCase() ?? '';
      final relatedUserRef =
          item.relatedUser?.referralCode?.toLowerCase() ?? '';
      final rule = item.rule.toLowerCase();
      final id = item.id.toLowerCase();

      return userEmail.contains(q) ||
          relatedUserEmail.contains(q) ||
          userRef.contains(q) ||
          relatedUserRef.contains(q) ||
          rule.contains(q) ||
          id.contains(q);
    }).toList();
  }
}

final adminReferralFraudFlagsViewModelProvider = NotifierProvider<
    AdminReferralFraudFlagsViewModel, AdminReferralFraudFlagsState>(
  AdminReferralFraudFlagsViewModel.new,
);

class AdminReferralFraudFlagsViewModel
    extends Notifier<AdminReferralFraudFlagsState> {
  @override
  AdminReferralFraudFlagsState build() {
    Future.microtask(() => loadFraudFlags());
    return const AdminReferralFraudFlagsState(isLoading: true);
  }

  AdminReferralApiService get _api =>
      ref.read(adminReferralApiServiceProvider);

  Future<void> loadFraudFlags() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _api.getFraudFlags(
        page: state.page,
        limit: state.limit,
        status: state.statusFilter,
        riskLevel: state.riskLevelFilter,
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

  void setStatusFilter(String status) {
    if (state.statusFilter == status) return;
    state = state.copyWith(statusFilter: status, page: 1);
    loadFraudFlags();
  }

  void setRiskLevelFilter(String riskLevel) {
    if (state.riskLevelFilter == riskLevel) return;
    state = state.copyWith(riskLevelFilter: riskLevel, page: 1);
    loadFraudFlags();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setPage(int page) {
    if (page == state.page || page < 1) return;
    state = state.copyWith(page: page);
    loadFraudFlags();
  }

  void setLimit(int limit) {
    if (limit == state.limit) return;
    state = state.copyWith(limit: limit, page: 1);
    loadFraudFlags();
  }

  Future<void> reviewFraudFlag(
    String id, {
    required String status,
    required String resolutionNote,
    required bool unholdReward,
  }) async {
    state = state.copyWith(isReviewing: true, clearError: true);
    try {
      await _api.reviewFraudFlag(
        id,
        status: status,
        resolutionNote: resolutionNote,
        unholdReward: unholdReward,
      );
      state = state.copyWith(isReviewing: false);
      await loadFraudFlags();
    } catch (e) {
      state = state.copyWith(
        isReviewing: false,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  void resetFilters() {
    state = state.copyWith(
      statusFilter: '--',
      riskLevelFilter: '--',
      searchQuery: '',
      page: 1,
    );
    loadFraudFlags();
  }
}
