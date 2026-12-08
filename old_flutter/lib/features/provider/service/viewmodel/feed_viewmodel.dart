import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/feed_detail/feed_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/get_feed/get_feed_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/get_feed/get_feed_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/submit_bid/submit_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/submit_bid/submit_bid_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/submit_bid/update_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/viewmodel/feed_repository.dart';

// Provider to track if we are currently loading more items (pagination)
final feedLoadingMoreProvider = StateProvider<bool>((ref) => false);

// Feed list provider
final feedViewModelProvider =
    AsyncNotifierProvider<FeedViewModel, List<FeedItem>>(FeedViewModel.new);

class FeedViewModel extends AsyncNotifier<List<FeedItem>> {
  GetFeedRequest _currentRequest = const GetFeedRequest();
  bool _hasMore = true;

  bool get hasMore => _hasMore;

  @override
  Future<List<FeedItem>> build() async {
    return <FeedItem>[];
  }

  Future<List<FeedItem>> loadFeed({GetFeedRequest? request}) async {
    _currentRequest = request ?? const GetFeedRequest(page: 1);
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final items = await ref
          .read(feedRepositoryProvider)
          .getFeed(request: _currentRequest);
      // If we got fewer items than the limit, there are likely no more items to fetch.
      _hasMore = items.length >= _currentRequest.limit;
      return items;
    });
    return state.value ?? [];
  }

  /// For Provider Home Job/Feed List pagination purposes. Load more data
  Future<void> loadMore() async {
    // Prevent multiple simultaneous load-more requests or loading when there's no more data
    if (ref.read(feedLoadingMoreProvider) || !_hasMore || state.isLoading)
      return;

    ref.read(feedLoadingMoreProvider.notifier).state = true;

    final nextPage = _currentRequest.page + 1;
    final nextRequest = _currentRequest.copyWith(page: nextPage);

    final result = await AsyncValue.guard(() async {
      final newItems = await ref
          .read(feedRepositoryProvider)
          .getFeed(request: nextRequest);

      _currentRequest = nextRequest;
      _hasMore = newItems.length >= nextRequest.limit;

      final currentItems = state.value ?? [];
      return [...currentItems, ...newItems];
    });

    if (result is AsyncData<List<FeedItem>>) {
      state = result;
    }

    ref.read(feedLoadingMoreProvider.notifier).state = false;
  }
}

// Job detail provider (family by job ID)
final feedJobDetailProvider = FutureProvider.autoDispose
    .family<FeedDetailResponse?, String>((ref, jobId) async {
      final authState = await ref.watch(authViewmodelProvider.future);
      if (!authState.isAuthenticated) return null;
      return ref.read(feedRepositoryProvider).getJobDetail(jobId: jobId);
    });

// Bid submission provider
final submitBidViewModelProvider =
    AsyncNotifierProvider<SubmitBidViewModel, SubmitBidResponse?>(
      SubmitBidViewModel.new,
    );

class SubmitBidViewModel extends AsyncNotifier<SubmitBidResponse?> {
  @override
  Future<SubmitBidResponse?> build() async => null;

  Future<bool> submitBid({required SubmitBidRequest request}) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(feedRepositoryProvider).submitBid(request: request),
    );
    state = result;
    return !result.hasError;
  }
}

// Update bid provider
final updateBidViewModelProvider =
    AsyncNotifierProvider<UpdateBidViewModel, bool>(UpdateBidViewModel.new);

class UpdateBidViewModel extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async => false;

  Future<bool> updateBid({required UpdateBidRequest request}) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(feedRepositoryProvider).updateBid(request: request),
    );
    state = result;
    return !result.hasError;
  }
}
