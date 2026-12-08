import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_conversation/post_conversation_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_bids_list/get_bids_list_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_bids_list/get_bids_list_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_bids_list/get_bids_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_select_bid/post_select_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_select_bid/post_select_bid_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/bids_list_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/patch_decline_bid/patch_decline_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/patch_decline_bid/patch_decline_bid_response.dart';

// =========================================================================
// UI PURE PAGINATION STATE MODEL
// =========================================================================
class BidsPaginationState {
  final List<BidsItem> items;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;

  const BidsPaginationState({
    required this.items,
    required this.currentPage,
    required this.hasReachedMax,
    this.isLoadingMore = false,
  });

  BidsPaginationState copyWith({
    List<BidsItem>? items,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return BidsPaginationState(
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

/// ViewModel for side-effect actions (mutations, chat creation, selections)
final bidsListViewModelProvider =
    AsyncNotifierProvider<BidsListViewModel, void>(BidsListViewModel.new);

/// Paginated Provider managed per unique Job ID
/// In Riverpod 3.x, autoDispose and family modifiers are applied like this on AsyncNotifierProvider
final paginatedBidsProvider = AsyncNotifierProvider.autoDispose
    .family<PaginatedBidsNotifier, BidsPaginationState, String>(
      (id) => PaginatedBidsNotifier(jobId: id), // Use ref.arg here!
    );

// =========================================================================
// VIEWMODELS / NOTIFIERS
// =========================================================================

/// Dedicated Notifier managing progressive, infinitely scrolling list states
/// FIX: In Riverpod 3.x, both family and auto-dispose types inherit from AsyncNotifier!
class PaginatedBidsNotifier extends AsyncNotifier<BidsPaginationState> {
  final String jobId;
  final int _perPageLimit = AppConstants.defaultLimitSize;

  PaginatedBidsNotifier({required this.jobId});

  @override
  Future<BidsPaginationState> build() async {
    return _fetchBidsPage(page: 1);
  }

  /// Internal worker mapping the network response properties to pure UI state
  Future<BidsPaginationState> _fetchBidsPage({required int page}) async {
    final repo = ref.read(bidsListRepositoryProvider);
    final request = GetBidsListRequest(
      id: jobId,
      page: page,
      limit: _perPageLimit,
    );

    final response = await repo.getAllBidsFromJob(request: request);
    final data = response.data;

    return BidsPaginationState(
      items: data.items,
      currentPage: data.page,
      hasReachedMax: data.page >= data.totalPages || data.items.isEmpty,
    );
  }

  /// Request next page increments elegantly without resetting scroll position
  Future<void> fetchNextPage() async {
    final currentState = state.value;
    if (currentState == null ||
        currentState.hasReachedMax ||
        currentState.isLoadingMore)
      return;

    // Transition state flag into sub-loading context safely
    state = AsyncValue.data(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = currentState.currentPage + 1;
      final nextPageState = await _fetchBidsPage(page: nextPage);

      state = AsyncValue.data(
        BidsPaginationState(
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

  /// Total Reset & Refresh state worker
  Future<void> refresh() async {
    // FIX: AsyncLoading() is deprecated in 3.x; use AsyncValue.loading()
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchBidsPage(page: 1));
  }
}

/// Main interaction handler for user actions & non-paginated queries
class BidsListViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// Retained Single Page Fetch (Falls back to defaults requested)
  Future<GetBidsListResponse> fetchBids({
    required String id,
    int page = 1,
  }) async {
    final repo = ref.read(bidsListRepositoryProvider);
    final request = GetBidsListRequest(id: id, page: page);
    return await repo.getAllBidsFromJob(request: request);
  }

  /// Refreshes the associated pagination stream by invalidating its cache entry
  Future<void> refresh(String jobId) async {
    state = const AsyncValue.loading();
    ref.invalidate(paginatedBidsProvider(jobId));
    state = const AsyncValue.data(null);
  }

  Future<PostConversationResponse> createConversation({
    required String recipientId,
    required String body,
    String? jobId,
  }) async {
    final repo = ref.read(bidsListRepositoryProvider);
    return await repo.createConversation(
      recipientId: recipientId,
      body: body,
      jobId: jobId,
    );
  }

  Future<PatchDeclineBidResponse> declineBidder({
    required PatchDeclineBidRequest request,
  }) async {
    final repo = ref.read(bidsListRepositoryProvider);
    return await repo.declineBidder(request: request);
  }

  Future<PostSelectBidResponse> selectBid({
    required PostSelectBidRequest request,
  }) async {
    try {
      final repo = ref.read(bidsListRepositoryProvider);
      return await repo.selectBid(request: request);
    } catch (e) {
      rethrow;
    }
  }
}
