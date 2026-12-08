import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_bid_counts/get_bid_counts_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_ms_counts/get_ms_counts_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_bids/get_my_bids_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_bids/get_my_bids_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_services/get_my_services_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_services/get_my_services_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_services/get_my_services_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/patch_job_status/patch_job_status_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/patch_job_status/patch_job_status_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/viewmodel/my_services_repository.dart';

// =========================================================================
// UI PURE PAGINATION STATE MODEL
// =========================================================================
class MyBidsPaginationState {
  final List<BidItem> items;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final String? currentSearch;
  final String? currentCategoryId;
  final String? currentLocationText;
  final double? currentMinPrice;
  final double? currentMaxPrice;

  const MyBidsPaginationState({
    required this.items,
    required this.currentPage,
    required this.hasReachedMax,
    this.isLoadingMore = false,
    this.currentSearch,
    this.currentCategoryId,
    this.currentLocationText,
    this.currentMinPrice,
    this.currentMaxPrice,
  });

  MyBidsPaginationState copyWith({
    List<BidItem>? items,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
    String? currentSearch,
    String? currentCategoryId,
    String? currentLocationText,
    double? currentMinPrice,
    double? currentMaxPrice,
  }) {
    return MyBidsPaginationState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentSearch: currentSearch ?? this.currentSearch,
      currentCategoryId: currentCategoryId ?? this.currentCategoryId,
      currentLocationText: currentLocationText ?? this.currentLocationText,
      currentMinPrice: currentMinPrice ?? this.currentMinPrice,
      currentMaxPrice: currentMaxPrice ?? this.currentMaxPrice,
    );
  }
}

class MyServicesPaginationState {
  final List<ServiceItem> items;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final String? currentSearch;
  final String? currentCategoryId;
  final String? currentLocationText;
  final double? currentMinPrice;
  final double? currentMaxPrice;

  const MyServicesPaginationState({
    required this.items,
    required this.currentPage,
    required this.hasReachedMax,
    this.isLoadingMore = false,
    this.currentSearch,
    this.currentCategoryId,
    this.currentLocationText,
    this.currentMinPrice,
    this.currentMaxPrice,
  });

  MyServicesPaginationState copyWith({
    List<ServiceItem>? items,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
    String? currentSearch,
    String? currentCategoryId,
    String? currentLocationText,
    double? currentMinPrice,
    double? currentMaxPrice,
  }) {
    return MyServicesPaginationState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentSearch: currentSearch ?? this.currentSearch,
      currentCategoryId: currentCategoryId ?? this.currentCategoryId,
      currentLocationText: currentLocationText ?? this.currentLocationText,
      currentMinPrice: currentMinPrice ?? this.currentMinPrice,
      currentMaxPrice: currentMaxPrice ?? this.currentMaxPrice,
    );
  }
}

// =========================================================================
// RIVERPOD 3.x PROVIDERS DEFINITIONS
// =========================================================================

final myServicesViewModelProvider =
    AsyncNotifierProvider<MyServicesViewModel, void>(MyServicesViewModel.new);

final myServiceCountsProvider = FutureProvider.autoDispose((ref) {
  return ref.read(myServicesViewModelProvider.notifier).getMsCounts();
});

final paginatedMyBidsProvider = AsyncNotifierProvider.autoDispose
    .family<
      PaginatedMyBidsNotifier,
      MyBidsPaginationState,
      ({String? bidStatus})
    >((params) => PaginatedMyBidsNotifier(bidStatus: params.bidStatus));

final paginatedMyServicesProvider = AsyncNotifierProvider.autoDispose
    .family<PaginatedMyServicesNotifier, MyServicesPaginationState, String>(
      (status) => PaginatedMyServicesNotifier(status: status),
    );

// =========================================================================
// VIEWMODELS / NOTIFIERS
// =========================================================================

class PaginatedMyBidsNotifier extends AsyncNotifier<MyBidsPaginationState> {
  final String? bidStatus;
  final int _perPageLimit = AppConstants.defaultLimitSize;

  PaginatedMyBidsNotifier({required this.bidStatus});

  @override
  Future<MyBidsPaginationState> build() async {
    return _fetchBidsPage(page: 1);
  }

  Future<MyBidsPaginationState> _fetchBidsPage({
    required int page,
    String? search,
    String? categoryId,
    String? locationText,
    double? minPrice,
    double? maxPrice,
  }) async {
    final repo = ref.read(myServicesRepositoryProvider);
    final request = GetMyBidsRequest(
      bidStatus: bidStatus,
      page: page,
      limit: _perPageLimit,
      search: search,
      categoryId: categoryId,
      locationText: locationText,
      minPrice: minPrice,
      maxPrice: maxPrice,
    );

    final response = await repo.getMyBids(request: request);
    final data = response.data;

    return MyBidsPaginationState(
      items: data.items,
      currentPage: data.page,
      hasReachedMax: data.page >= data.totalPages || data.items.isEmpty,
      currentSearch: search,
      currentCategoryId: categoryId,
      currentLocationText: locationText,
      currentMinPrice: minPrice,
      currentMaxPrice: maxPrice,
    );
  }

  Future<void> fetchNextPage() async {
    final currentState = state.value;
    if (currentState == null ||
        currentState.hasReachedMax ||
        currentState.isLoadingMore)
      return;

    state = AsyncValue.data(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPageState = await _fetchBidsPage(
        page: currentState.currentPage + 1,
        search: currentState.currentSearch,
        categoryId: currentState.currentCategoryId,
        locationText: currentState.currentLocationText,
        minPrice: currentState.currentMinPrice,
        maxPrice: currentState.currentMaxPrice,
      );

      state = AsyncValue.data(
        currentState.copyWith(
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

  Future<void> refresh({
    String? search,
    String? categoryId,
    String? locationText,
    double? minPrice,
    double? maxPrice,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _fetchBidsPage(
        page: 1,
        search: search,
        categoryId: categoryId,
        locationText: locationText,
        minPrice: minPrice,
        maxPrice: maxPrice,
      ),
    );
  }
}

class PaginatedMyServicesNotifier
    extends AsyncNotifier<MyServicesPaginationState> {
  final String status;
  final int _perPageLimit = AppConstants.defaultLimitSize;

  PaginatedMyServicesNotifier({required this.status});

  @override
  Future<MyServicesPaginationState> build() async {
    return _fetchServicesPage(page: 1);
  }

  Future<MyServicesPaginationState> _fetchServicesPage({
    required int page,
    String? search,
    String? categoryId,
    String? locationText,
    double? minPrice,
    double? maxPrice,
  }) async {
    final repo = ref.read(myServicesRepositoryProvider);
    final request = GetMyServicesRequest(
      status: status,
      page: page,
      limit: _perPageLimit,
      search: search,
      category: categoryId,
      locationText: locationText,
      minPrice: minPrice,
      maxPrice: maxPrice,
    );

    final response = await repo.getMyServices(request: request);
    final data = response.data;

    return MyServicesPaginationState(
      items: data.items,
      currentPage: data.page,
      hasReachedMax: data.page >= data.totalPages || data.items.isEmpty,
      currentSearch: search,
      currentCategoryId: categoryId,
      currentLocationText: locationText,
      currentMinPrice: minPrice,
      currentMaxPrice: maxPrice,
    );
  }

  Future<void> fetchNextPage() async {
    final currentState = state.value;
    if (currentState == null ||
        currentState.hasReachedMax ||
        currentState.isLoadingMore)
      return;

    state = AsyncValue.data(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPageState = await _fetchServicesPage(
        page: currentState.currentPage + 1,
        search: currentState.currentSearch,
        categoryId: currentState.currentCategoryId,
        locationText: currentState.currentLocationText,
        minPrice: currentState.currentMinPrice,
        maxPrice: currentState.currentMaxPrice,
      );

      state = AsyncValue.data(
        currentState.copyWith(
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

  Future<void> refresh({
    String? search,
    String? categoryId,
    String? locationText,
    double? minPrice,
    double? maxPrice,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _fetchServicesPage(
        page: 1,
        search: search,
        categoryId: categoryId,
        locationText: locationText,
        minPrice: minPrice,
        maxPrice: maxPrice,
      ),
    );
  }
}

class MyServicesViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<GetBidCountsResponse> getBidCounts() async {
    return await ref.read(myServicesRepositoryProvider).getBidCounts();
  }

  Future<GetMsCountsResponse> getMsCounts() async {
    return await ref.read(myServicesRepositoryProvider).getMsCounts();
  }

  Future<GetMyServicesResponse> getMyServices({
    required GetMyServicesRequest request,
  }) async {
    return await ref
        .read(myServicesRepositoryProvider)
        .getMyServices(request: request);
  }

  Future<PatchJobStatusResponse> patchJobStatus({
    required PatchJobStatusRequest request,
  }) async {
    try {
      return await ref
          .read(myServicesRepositoryProvider)
          .patchJobStatus(request: request);
    } catch (e) {
      rethrow;
    }
  }
}

// Bids Pagination Providers
final bidsLoadingMoreProvider = StateProvider<bool>((ref) => false);

final bidsViewModelProvider =
    AsyncNotifierProvider<BidsViewModel, List<BidItem>>(BidsViewModel.new);

class BidsViewModel extends AsyncNotifier<List<BidItem>> {
  GetMyBidsRequest _currentRequest = const GetMyBidsRequest();
  bool _hasMore = true;

  bool get hasMore => _hasMore;

  @override
  Future<List<BidItem>> build() async {
    return await loadBids();
  }

  Future<List<BidItem>> loadBids({GetMyBidsRequest? request}) async {
    _currentRequest = request ?? const GetMyBidsRequest(page: 1);
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final response = await ref
          .read(myServicesRepositoryProvider)
          .getMyBids(request: _currentRequest);
      _hasMore = response.data.page < response.data.totalPages;
      return response.data.items;
    });
    return state.value ?? [];
  }

  Future<void> loadMore() async {
    if (ref.read(bidsLoadingMoreProvider) || !_hasMore || state.isLoading)
      return;

    ref.read(bidsLoadingMoreProvider.notifier).state = true;

    final nextPage = _currentRequest.page + 1;
    final nextRequest = _currentRequest.copyWith(page: nextPage);

    final result = await AsyncValue.guard(() async {
      final response = await ref
          .read(myServicesRepositoryProvider)
          .getMyBids(request: nextRequest);

      _currentRequest = nextRequest;
      _hasMore = response.data.page < response.data.totalPages;

      final currentItems = state.value ?? [];
      return [...currentItems, ...response.data.items];
    });

    if (result is AsyncData<List<BidItem>>) {
      state = result;
    }

    ref.read(bidsLoadingMoreProvider.notifier).state = false;
  }
}

// --- Unified My Services Pagination Providers ---

final servicesLoadingMoreProvider = StateProvider<bool>((ref) => false);

final servicesViewModelProvider =
    AsyncNotifierProvider<ServicesViewModel, List<ServiceItem>>(
      ServicesViewModel.new,
    );

class ServicesViewModel extends AsyncNotifier<List<ServiceItem>> {
  GetMyServicesRequest _currentRequest = const GetMyServicesRequest();
  bool _hasMore = true;

  bool get hasMore => _hasMore;

  @override
  Future<List<ServiceItem>> build() async {
    return await loadServices(request: GetMyServicesRequest(status: "to_do"));
  }

  Future<List<ServiceItem>> loadServices({
    required GetMyServicesRequest request,
  }) async {
    _currentRequest = request.copyWith(page: 1);
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final response = await ref
          .read(myServicesRepositoryProvider)
          .getMyServices(request: _currentRequest);
      _hasMore = response.data.page < response.data.totalPages;
      return response.data.items;
    });
    return state.value ?? [];
  }

  Future<void> loadMore() async {
    if (ref.read(servicesLoadingMoreProvider) || !_hasMore || state.isLoading)
      return;

    ref.read(servicesLoadingMoreProvider.notifier).state = true;

    final nextPage = _currentRequest.page + 1;
    final nextRequest = _currentRequest.copyWith(page: nextPage);

    final result = await AsyncValue.guard(() async {
      final response = await ref
          .read(myServicesRepositoryProvider)
          .getMyServices(request: nextRequest);

      _currentRequest = nextRequest;
      _hasMore = response.data.page < response.data.totalPages;

      final currentItems = state.value ?? [];
      return [...currentItems, ...response.data.items];
    });

    if (result is AsyncData<List<ServiceItem>>) {
      state = result;
    }

    ref.read(servicesLoadingMoreProvider.notifier).state = false;
  }
}
