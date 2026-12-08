import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_all_warning_threads/get_all_warning_threads_request_model.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_all_warning_threads/get_all_warning_threads_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_conversation/get_conversation_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/chat_repository.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/message_viewmodel.dart';

// Import Admin/General Data Models cleanly as requested
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_request_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// =========================================================================
// UI PURE PAGINATION STATE MODELS
// =========================================================================

class ConversationPaginationState {
  final List<ConversationItem> items;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final String? currentSearch;
  final int unreadCount;

  const ConversationPaginationState({
    required this.items,
    required this.currentPage,
    required this.hasReachedMax,
    this.isLoadingMore = false,
    this.currentSearch,
    this.unreadCount = 0,
  });

  ConversationPaginationState copyWith({
    List<ConversationItem>? items,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
    String? currentSearch,
    int? unreadCount,
  }) {
    return ConversationPaginationState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentSearch: currentSearch ?? this.currentSearch,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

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
  final List<WarningThreadItem> items;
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
    List<WarningThreadItem>? items,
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

/// ViewModel for side-effect actions (mutations, chat creation, selections)
final conversationViewModelProvider =
    AsyncNotifierProvider<ConversationViewModel, void>(
      ConversationViewModel.new,
    );

/// Paginated Provider for user conversations
final paginatedConversationProvider =
    AsyncNotifierProvider<
      PaginatedConversationNotifier,
      ConversationPaginationState
    >(PaginatedConversationNotifier.new);

/// ViewModel for side-effect actions (mutations, etc.) for support tickets
final supportTicketsConversationViewModelProvider =
    AsyncNotifierProvider<SupportTicketsViewModel, void>(
      SupportTicketsViewModel.new,
    );

/// Paginated Provider for support tickets
final paginatedSupportTicketsProvider =
    AsyncNotifierProvider<
      PaginatedSupportTicketsNotifier,
      SupportTicketsPaginationState
    >(PaginatedSupportTicketsNotifier.new);

/// ViewModel for side-effect actions (mutations, etc.) for warning threads
final warningThreadsConversationViewModelProvider =
    AsyncNotifierProvider<WarningThreadsViewModel, void>(
      WarningThreadsViewModel.new,
    );

/// Paginated Provider for warning threads
final paginatedWarningThreadsProvider =
    AsyncNotifierProvider<
      PaginatedWarningThreadsNotifier,
      WarningThreadsPaginationState
    >(PaginatedWarningThreadsNotifier.new);

// =========================================================================
// VIEWMODELS / NOTIFIERS
// =========================================================================

/// Dedicated Notifier managing progressive, infinitely scrolling list states for Conversations
/// Dedicated Notifier managing progressive, infinitely scrolling list states for Conversations
class PaginatedConversationNotifier
    extends AsyncNotifier<ConversationPaginationState> {
  final int _perPageLimit = AppConstants.defaultLimitSize;

  @override
  Future<ConversationPaginationState> build() async {
    return _fetchConversationsPage(page: 1);
  }

  Future<ConversationPaginationState> _fetchConversationsPage({
    required int page,
    String? search,
  }) async {
    final repo = ref.read(conversationRepositoryProvider);
    final res = await repo.fetchConversations(
      page: page,
      limit: _perPageLimit,
      search: search,
    );

    // 🟢 Exact match to support/warning threads structure
    int totalUnread = 0;
    try {
      final user = await Supabase.instance.client.auth.getUser();
      if (user.user?.userMetadata?['role'] != 'admin') {
        final countRes = await repo
            .getMessageCount(); // 👈 Adjust to your actual repository method name if different
        totalUnread = countRes.data?.count ?? 0;
      }
    } catch (e) {
      debugPrint('Error fetching conversation unread count: $e');
    }

    return ConversationPaginationState(
      items: res.data?.items ?? [],
      currentPage: res.data?.page ?? 1,
      hasReachedMax:
          (res.data?.page ?? 1) >= (res.data?.totalPages ?? 1) ||
          (res.data?.items ?? []).isEmpty,
      currentSearch: search,
      unreadCount: totalUnread, // 🟢 Updated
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
      final nextPageState = await _fetchConversationsPage(
        page: nextPage,
        search: currentState.currentSearch,
      );

      state = AsyncValue.data(
        ConversationPaginationState(
          items: [...currentState.items, ...nextPageState.items],
          currentPage: nextPageState.currentPage,
          hasReachedMax: nextPageState.hasReachedMax,
          isLoadingMore: false,
          currentSearch: nextPageState.currentSearch,
          unreadCount: nextPageState.unreadCount, // 🟢 Updated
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
      () => _fetchConversationsPage(page: 1, search: search),
    );
  }

  /// Updates a single conversation item in the list reactively and brings it to the top.
  void updateConversationItem({
    required String conversationId,
    String? newMessage,
    DateTime? messageTime,
    int? setUnreadCount,
    bool incrementUnread = false,
  }) {
    state.whenData((data) {
      ConversationItem? target;
      final others = <ConversationItem>[];

      for (final item in data.items) {
        if (item.id == conversationId) {
          int newUnread = setUnreadCount ?? item.unreadCount;
          if (incrementUnread) {
            newUnread = item.unreadCount + 1;
          }

          target = item.copyWith(
            unreadCount: newUnread,
            lastMessage: item.lastMessage.copyWith(
              body: newMessage ?? item.lastMessage.body,
              createdAt: messageTime ?? item.lastMessage.createdAt,
            ),
          );
        } else {
          others.add(item);
        }
      }

      if (target != null) {
        state = AsyncData(
          data.copyWith(
            items: [target, ...others],
            unreadCount: incrementUnread
                ? (data.unreadCount + 1)
                : data.unreadCount,
          ),
        );
      }
    });
  }
}

/// Main interaction handler for user actions & non-paginated queries for Conversations
class ConversationViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> refresh({String? search}) async {
    ref.read(paginatedConversationProvider.notifier).refresh(search: search);
  }

  Future<void> search(String query) async {
    ref.read(paginatedConversationProvider.notifier).refresh(search: query);
  }

  Future<void> switchConversation(String conversationID) async {
    ref.invalidate(messagesViewModelProvider(conversationID));
    // SocketIoService.instance.joinConversation(conversationID);
  }

  void updateConversationPreview(
    ConversationItem item, {
    bool incrementUnread = false,
  }) {
    ref
        .read(paginatedConversationProvider.notifier)
        .updateConversationItem(
          conversationId: item.id,
          newMessage: item.lastMessage.body,
          messageTime: item.lastMessage.createdAt,
          setUnreadCount: incrementUnread ? null : item.unreadCount,
          incrementUnread: incrementUnread,
        );
  }

  void updateSupportTicketItemPreview(
    SupportTicketItem item, {
    bool incrementUnread = false,
  }) {
    ref
        .read(paginatedSupportTicketsProvider.notifier)
        .updateSupportTicketItem(
          ticketId: item.id,
          newMessage: item.lastMessageBody ?? '',
          messageTime: item.lastMessageAt ?? DateTime.now(),
          incrementUnread: incrementUnread,
        );
  }

  void updateWarningThreadItemPreview(
    WarningThreadItem item, {
    bool incrementUnread = false,
  }) {
    ref
        .read(paginatedWarningThreadsProvider.notifier)
        .updateWarningThreadItem(
          threadId: item.id,
          newMessage: item.lastMessageBody ?? "",
          messageTime: item.lastMessageAt ?? DateTime.now(),
          incrementUnread: incrementUnread,
        );
  }
}

// ─── PAGINATED SUPPORT TICKETS NOTIFIER ───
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
    final repo = ref.read(conversationRepositoryProvider);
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
          unreadCount: nextPageState.unreadCount,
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

  /// Updates a single support ticket item in the list reactively and brings it to the top.
  void updateSupportTicketItem({
    required String ticketId,
    required String newMessage,
    required DateTime messageTime,
    bool incrementUnread = false,
  }) {
    state.whenData((data) {
      SupportTicketItem? target;
      final others = <SupportTicketItem>[];

      for (final item in data.items) {
        if (item.id == ticketId) {
          int newUnread = item.unreadCount ?? 0;
          if (incrementUnread) {
            newUnread++;
          }
          target = item.copyWith(
            lastMessageBody: newMessage,
            lastMessageAt: messageTime,
            unreadCount: newUnread,
          );
        } else {
          others.add(item);
        }
      }

      if (target != null) {
        state = AsyncData(
          data.copyWith(
            items: [target, ...others],
            unreadCount: incrementUnread
                ? (data.unreadCount + 1)
                : data.unreadCount,
          ),
        );
      }
    });
  }
}

class SupportTicketsViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> refresh({String? search}) async {
    ref.read(paginatedSupportTicketsProvider.notifier).refresh(search: search);
  }

  Future<void> search(String query) async {
    ref.read(paginatedSupportTicketsProvider.notifier).refresh(search: query);
  }
}

// ─── PAGINATED WARNING THREADS NOTIFIER ───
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
    final repo = ref.read(conversationRepositoryProvider);
    final request = GetAllWarningThreadsRequestModel(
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
          unreadCount: nextPageState.unreadCount,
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

  /// Updates a single warning thread item in the list reactively and brings it to the top.
  void updateWarningThreadItem({
    required String threadId,
    required String newMessage,
    required DateTime messageTime,
    bool incrementUnread = false,
  }) {
    state.whenData((data) {
      WarningThreadItem? target;
      final others = <WarningThreadItem>[];

      for (final item in data.items) {
        if (item.id == threadId) {
          int newUnread = item.unreadCount;
          if (incrementUnread) {
            newUnread++;
          }
          target = item.copyWith(
            lastMessageBody: newMessage,
            lastMessageAt: messageTime,
            unreadCount: newUnread,
          );
        } else {
          others.add(item);
        }
      }

      if (target != null) {
        state = AsyncData(
          data.copyWith(
            items: [target, ...others],
            unreadCount: incrementUnread
                ? (data.unreadCount + 1)
                : data.unreadCount,
          ),
        );
      }
    });
  }
}

class WarningThreadsViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> refresh({bool? isClosed, String? search}) async {
    ref
        .read(paginatedWarningThreadsProvider.notifier)
        .refresh(isClosed: isClosed, search: search);
  }

  Future<void> search(String query) async {
    ref.read(paginatedWarningThreadsProvider.notifier).refresh(search: query);
  }
}
