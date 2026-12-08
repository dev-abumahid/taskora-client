import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_admin_warning_threads/get_all_admin_warning_threads_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_admin_warning_threads/get_all_admin_warning_threads_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_chat_repository.dart';

// =========================================================================
// PAGINATION STATE MODELS
// =========================================================================

class SupportTicketsPaginationState {
  final List<SupportTicketItem> items;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final String? currentSearch;
  final int unreadCount;

  const SupportTicketsPaginationState({
    required this.items,
    required this.currentPage,
    required this.hasReachedMax,
    this.isLoadingMore = false,
    this.currentSearch,
    this.unreadCount = 0,
  });

  SupportTicketsPaginationState copyWith({
    List<SupportTicketItem>? items,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
    String? currentSearch,
    int? unreadCount,
  }) {
    return SupportTicketsPaginationState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentSearch: currentSearch ?? this.currentSearch,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

class WarningThreadsPaginationState {
  final List<AdminWarningThreadItem> items;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final bool? currentIsClosed;
  final String? currentSearch;
  final int unreadCount;

  const WarningThreadsPaginationState({
    required this.items,
    required this.currentPage,
    required this.hasReachedMax,
    this.isLoadingMore = false,
    this.currentIsClosed,
    this.currentSearch,
    this.unreadCount = 0,
  });

  WarningThreadsPaginationState copyWith({
    List<AdminWarningThreadItem>? items,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
    bool? currentIsClosed,
    String? currentSearch,
    int? unreadCount,
  }) {
    return WarningThreadsPaginationState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentIsClosed: currentIsClosed ?? this.currentIsClosed,
      currentSearch: currentSearch ?? this.currentSearch,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

// =========================================================================
// RIVERPOD PROVIDERS DEFINITIONS
// =========================================================================

/// ViewModel for side-effect actions (mutations, etc.) for support tickets
final adminSupportTicketsConversationViewModelProvider =
    AsyncNotifierProvider<SupportTicketsViewModel, void>(
      SupportTicketsViewModel.new,
    );

/// Paginated Provider for support tickets
final paginatedAdminSupportTicketsProvider =
    AsyncNotifierProvider<
      PaginatedSupportTicketsNotifier,
      SupportTicketsPaginationState
    >(PaginatedSupportTicketsNotifier.new);

/// ViewModel for side-effect actions (mutations, etc.) for warning threads
final adminWarningThreadsConversationViewModelProvider =
    AsyncNotifierProvider<WarningThreadsViewModel, void>(
      WarningThreadsViewModel.new,
    );

/// Paginated Provider for warning threads
final paginatedAdminWarningThreadsProvider =
    AsyncNotifierProvider<
      PaginatedWarningThreadsNotifier,
      WarningThreadsPaginationState
    >(PaginatedWarningThreadsNotifier.new);

// =========================================================================
// NOTIFIERS
// =========================================================================

/// Dedicated Notifier managing progressive, infinitely scrolling list states for Support Tickets
class PaginatedSupportTicketsNotifier
    extends AsyncNotifier<SupportTicketsPaginationState> {
  final int _perPageLimit = AppConstants.defaultLimitSize;

  @override
  Future<SupportTicketsPaginationState> build() async {
    return _fetchSupportTicketsPage(page: 1);
  }

  Future<SupportTicketsPaginationState> _fetchSupportTicketsPage({
    int page = 1,
    String? search,
  }) async {
    final repo = ref.read(adminConversationRepositoryProvider);
    final request = GetAllSupportTicketsRequestModel(
      page: page,
      limit: _perPageLimit,
      search: search,
    );

    final res = await repo.fetchSupportTickets(request);

    int totalUnread = 0;
    try {
      final countRes = await repo.getSupportMessageCount();
      totalUnread = countRes.data?.count ?? 0;
    } catch (e) {
      debugPrint('Error fetching support count: $e');
    }

    return SupportTicketsPaginationState(
      items: res.data?.items ?? [],
      currentPage: res.data?.page ?? 1,
      hasReachedMax:
          (res.data?.page ?? 1) >= (res.data?.totalPages ?? 1) ||
          (res.data?.items ?? []).isEmpty,
      currentSearch: search,
      unreadCount: totalUnread,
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
      final nextPageState = await _fetchSupportTicketsPage(
        page: nextPage,
        search: currentState.currentSearch,
      );

      state = AsyncValue.data(
        SupportTicketsPaginationState(
          items: [...currentState.items, ...nextPageState.items],
          currentPage: nextPageState.currentPage,
          hasReachedMax: nextPageState.hasReachedMax,
          isLoadingMore: false,
          currentSearch: nextPageState.currentSearch,
        ),
      );
    } catch (e, st) {
      state = AsyncValue.data(currentState.copyWith(isLoadingMore: false));
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh({String? search}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _fetchSupportTicketsPage(page: 1, search: search),
    );
  }
}

class SupportTicketsViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> refresh({String? search}) async {
    ref
        .read(paginatedAdminSupportTicketsProvider.notifier)
        .refresh(search: search);
  }

  Future<void> search(String query) async {
    ref
        .read(paginatedAdminSupportTicketsProvider.notifier)
        .refresh(search: query);
  }
}

/// Dedicated Notifier managing progressive, infinitely scrolling list states for Warning Threads
class PaginatedWarningThreadsNotifier
    extends AsyncNotifier<WarningThreadsPaginationState> {
  final int _perPageLimit = AppConstants.defaultLimitSize;

  @override
  Future<WarningThreadsPaginationState> build() async {
    return _fetchWarningThreadsPage(page: 1);
  }

  Future<WarningThreadsPaginationState> _fetchWarningThreadsPage({
    int page = 1,
    bool? isClosed,
    String? search,
  }) async {
    final repo = ref.read(adminConversationRepositoryProvider);
    final request = GetAllAdminWarningThreadsRequestModel(
      page: page,
      limit: _perPageLimit,
      isClosed: isClosed,
      search: search,
    );

    final res = await repo.fetchWarningThreads(request);

    int totalUnread = 0;
    try {
      final countRes = await repo.getWtMessageCount();
      totalUnread = countRes.data?.count ?? 0;
    } catch (e) {
      debugPrint('Error fetching warning thread count: $e');
    }

    return WarningThreadsPaginationState(
      items: res.data?.items ?? [],
      currentPage: res.data?.page ?? 1,
      hasReachedMax:
          (res.data?.page ?? 1) >= (res.data?.totalPages ?? 1) ||
          (res.data?.items ?? []).isEmpty,
      currentIsClosed: isClosed,
      currentSearch: search,
      unreadCount: totalUnread,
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
      final nextPageState = await _fetchWarningThreadsPage(
        page: nextPage,
        isClosed: currentState.currentIsClosed,
        search: currentState.currentSearch,
      );

      state = AsyncValue.data(
        WarningThreadsPaginationState(
          items: [...currentState.items, ...nextPageState.items],
          currentPage: nextPageState.currentPage,
          hasReachedMax: nextPageState.hasReachedMax,
          isLoadingMore: false,
          currentIsClosed: nextPageState.currentIsClosed,
          currentSearch: nextPageState.currentSearch,
        ),
      );
    } catch (e, st) {
      state = AsyncValue.data(currentState.copyWith(isLoadingMore: false));
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh({bool? isClosed, String? search}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () =>
          _fetchWarningThreadsPage(page: 1, isClosed: isClosed, search: search),
    );
  }
}

class WarningThreadsViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> refresh({bool? isClosed, String? search}) async {
    ref
        .read(paginatedAdminWarningThreadsProvider.notifier)
        .refresh(isClosed: isClosed, search: search);
  }

  Future<void> search(String query) async {
    ref
        .read(paginatedAdminWarningThreadsProvider.notifier)
        .refresh(search: query);
  }
}
