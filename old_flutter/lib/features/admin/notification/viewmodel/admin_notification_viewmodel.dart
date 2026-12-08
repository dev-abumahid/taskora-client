import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/admin/notification/model/get_bid_notifications/get_bid_notifications_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/notification/model/get_bid_notifications/notification_item.dart';
import 'package:service_marketplace_au_frontend/features/admin/notification/viewmodel/admin_bid_notification_repository.dart';

// =========================================================================
// UI PURE PAGINATION STATE MODEL
// =========================================================================
class BidNotificationPaginationState {
  final List<BidNotificationItem> items;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;

  const BidNotificationPaginationState({
    required this.items,
    required this.currentPage,
    required this.hasReachedMax,
    this.isLoadingMore = false,
  });

  BidNotificationPaginationState copyWith({
    List<BidNotificationItem>? items,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return BidNotificationPaginationState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

// =========================================================================
// RIVERPOD 3.x PROVIDERS DEFINITIONS
// =========================================================================

/// ViewModel for side-effect actions (mutations, etc.)
final adminBidNotificationViewModelProvider =
    AsyncNotifierProvider<AdminBidNotificationViewModel, void>(
      AdminBidNotificationViewModel.new,
    );

/// Paginated Provider for bid notifications
final paginatedBidNotificationsProvider =
    AsyncNotifierProvider.autoDispose<
      PaginatedBidNotificationsNotifier,
      BidNotificationPaginationState
    >(PaginatedBidNotificationsNotifier.new);

// =========================================================================
// VIEWMODELS / NOTIFIERS
// =========================================================================

/// Dedicated Notifier managing progressive, infinitely scrolling list states
class PaginatedBidNotificationsNotifier
    extends AsyncNotifier<BidNotificationPaginationState> {
  final int _perPageLimit = AppConstants.defaultLimitSize;

  @override
  Future<BidNotificationPaginationState> build() async {
    return _fetchNotificationsPage(page: 1);
  }

  Future<BidNotificationPaginationState> _fetchNotificationsPage({
    required int page,
  }) async {
    final repo = ref.read(adminBidNotificationRepositoryProvider);
    final response = await repo.fetchBidNotifications(
      request: GetBidNotificationsRequest(
        page: page,
        limit: _perPageLimit,
        sortBy: 'createdAt',
        order: 'DESC',
      ),
    );
    final data = response.data;

    return BidNotificationPaginationState(
      items: data.items,
      currentPage: data.page,
      hasReachedMax: data.page >= data.totalPages || data.items.isEmpty,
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
      final nextPageState = await _fetchNotificationsPage(page: nextPage);

      state = AsyncValue.data(
        BidNotificationPaginationState(
          items: [...currentState.items, ...nextPageState.items],
          currentPage: nextPageState.currentPage,
          hasReachedMax: nextPageState.hasReachedMax,
          isLoadingMore: false,
        ),
      );
    } catch (e, st) {
      state = AsyncValue.data(currentState.copyWith(isLoadingMore: false));
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchNotificationsPage(page: 1));
  }
}

class AdminBidNotificationViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    ref.invalidate(paginatedBidNotificationsProvider);
  }
}
