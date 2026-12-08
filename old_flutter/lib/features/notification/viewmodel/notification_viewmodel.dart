import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/viewmodel/badge_provider.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/viewmodel/badge_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/notification/model/get_notifications/notification_item.dart';
import 'package:service_marketplace_au_frontend/features/notification/viewmodel/notification_repository.dart';

// =========================================================================
// UI PURE PAGINATION STATE MODEL
// =========================================================================
class NotificationPaginationState {
  final List<NotificationItem> items;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;

  const NotificationPaginationState({
    required this.items,
    required this.currentPage,
    required this.hasReachedMax,
    this.isLoadingMore = false,
  });

  NotificationPaginationState copyWith({
    List<NotificationItem>? items,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return NotificationPaginationState(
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
final notificationViewModelProvider =
    AsyncNotifierProvider<NotificationViewModel, void>(
      NotificationViewModel.new,
    );

/// Paginated Provider for notifications
final paginatedNotificationsProvider =
    AsyncNotifierProvider.autoDispose<
      PaginatedNotificationsNotifier,
      NotificationPaginationState
    >(PaginatedNotificationsNotifier.new);

// =========================================================================
// VIEWMODELS / NOTIFIERS
// =========================================================================

/// Dedicated Notifier managing progressive, infinitely scrolling list states
class PaginatedNotificationsNotifier
    extends AsyncNotifier<NotificationPaginationState> {
  final int _perPageLimit = AppConstants.defaultLimitSize;

  @override
  Future<NotificationPaginationState> build() async {
    return _fetchNotificationsPage(page: 1);
  }

  Future<NotificationPaginationState> _fetchNotificationsPage({
    required int page,
  }) async {
    final repo = ref.read(notificationRepositoryProvider);
    final response = await repo.fetchNotifications(
      page: page,
      limit: _perPageLimit,
    );
    final data = response.data;

    return NotificationPaginationState(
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
        NotificationPaginationState(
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

class NotificationViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    ref.invalidate(paginatedNotificationsProvider);
    state = const AsyncValue.data(null);
  }

  Future<void> markAsRead(String notificationId) async {
    final repo = ref.read(notificationRepositoryProvider);
    await repo.markNotificationAsRead(notificationID: notificationId);
    ref.read(badgeViewModelProvider).loadBadges();
    await refresh();
  }

  Future<void> markAllAsRead() async {
    final repo = ref.read(notificationRepositoryProvider);
    await repo.markAllNotificationsAsRead();
    ref.read(badgeViewModelProvider).loadBadges();
    await refresh();
  }

  Future<void> registerFcmToken({required String token}) async {
    final repo = ref.read(notificationRepositoryProvider);
    await repo.registerFcmToken(token: token);
  }

  Future<void> removeFcmToken({required String token}) async {
    final repo = ref.read(notificationRepositoryProvider);
    await repo.removeFcmToken(token: token);
  }
}
