import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_requested_services/get_requested_services_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_requested_services/get_requested_services_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_rs_counts/get_rs_counts_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_rs_counts/get_rs_counts_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/viewmodel/requested_services_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_job_review/post_job_review_request.dart';

// =========================================================================
// UI PURE PAGINATION STATE MODEL
// =========================================================================
class RequestedServicesPaginationState {
  final List<ServiceItem> items;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final String? currentSearch;
  final String? currentCategoryId;
  final String? currentLocationText;

  const RequestedServicesPaginationState({
    required this.items,
    required this.currentPage,
    required this.hasReachedMax,
    this.isLoadingMore = false,
    this.currentSearch,
    this.currentCategoryId,
    this.currentLocationText,
  });

  RequestedServicesPaginationState copyWith({
    List<ServiceItem>? items,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
    String? currentSearch,
    String? currentCategoryId,
    String? currentLocationText,
  }) {
    return RequestedServicesPaginationState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentSearch: currentSearch ?? this.currentSearch,
      currentCategoryId: currentCategoryId ?? this.currentCategoryId,
      currentLocationText: currentLocationText ?? this.currentLocationText,
    );
  }
}

// =========================================================================
// RIVERPOD 3.x PROVIDERS DEFINITIONS
// =========================================================================

/// ViewModel for side-effect actions (mutations, reviews)
final requestedServicesViewModelProvider =
    AsyncNotifierProvider<RequestedServicesViewModel, void>(
      RequestedServicesViewModel.new,
    );

/// NEW: Auto-disposed provider for fetching tab status counts seamlessly on load
final requestedServicesCountsProvider =
    FutureProvider.autoDispose<GetRsCountsResponse>((ref) async {
      final viewModel = ref.read(requestedServicesViewModelProvider.notifier);
      return viewModel.getStatusCounts(request: GetRsCountsRequest());
    });

/// Paginated Provider managed per status filter (e.g., 'all', 'open', 'ongoing')
final paginatedRequestedServicesProvider = AsyncNotifierProvider.autoDispose
    .family<
      PaginatedRequestedServicesNotifier,
      RequestedServicesPaginationState,
      String
    >((status) => PaginatedRequestedServicesNotifier(status: status));

// =========================================================================
// VIEWMODELS / NOTIFIERS
// =========================================================================

class PaginatedRequestedServicesNotifier
    extends AsyncNotifier<RequestedServicesPaginationState> {
  final String status;
  final int _perPageLimit = AppConstants.defaultLimitSize;

  PaginatedRequestedServicesNotifier({required this.status});

  @override
  Future<RequestedServicesPaginationState> build() async {
    return _fetchServicesPage(page: 1);
  }

  Future<RequestedServicesPaginationState> _fetchServicesPage({
    required int page,
    String? search,
    String? categoryId,
    String? locationText,
  }) async {
    final repo = ref.read(requestedServicesRepositoryProvider);
    final request = GetRequestedServicesRequest(
      status: status,
      page: page,
      limit: _perPageLimit,
      search: search,
      categoryId: categoryId,
      locationText: locationText,
    );

    final response = await repo.getAllRequestedServices(request: request);
    final data = response.data;

    return RequestedServicesPaginationState(
      items: data.items,
      currentPage: data.page,
      hasReachedMax: data.page >= data.totalPages || data.items.isEmpty,
      currentSearch: search,
      currentCategoryId: categoryId,
      currentLocationText: locationText,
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
      final nextPage = currentState.currentPage + 1;
      final nextPageState = await _fetchServicesPage(
        page: nextPage,
        search: currentState.currentSearch,
        categoryId: currentState.currentCategoryId,
        locationText: currentState.currentLocationText,
      );
      if (!ref.mounted) return;
      state = AsyncValue.data(
        RequestedServicesPaginationState(
          items: [...currentState.items, ...nextPageState.items],
          currentPage: nextPageState.currentPage,
          hasReachedMax: nextPageState.hasReachedMax,
          isLoadingMore: false,
          currentSearch: nextPageState.currentSearch,
          currentCategoryId: nextPageState.currentCategoryId,
          currentLocationText: nextPageState.currentLocationText,
        ),
      );
    } catch (e, st) {
      if (!ref.mounted) return;
      state = AsyncValue.data(currentState.copyWith(isLoadingMore: false));
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh({
    String? search,
    String? categoryId,
    String? locationText,
  }) async {
    state = const AsyncValue.loading();
    // Fetch page data cleanly outside the assignment statement
    final newState = await AsyncValue.guard(
      () => _fetchServicesPage(
        page: 1,
        search: search,
        categoryId: categoryId,
        locationText: locationText,
      ),
    );

    // 🔴 FIX: Ensure the user hasn't left the page before updating the state
    if (!ref.mounted) return;
    state = newState;
  }
}

class RequestedServicesViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// Retained Single Page Fetch (for non-paginated use-cases)
  Future<GetRequestedServicesResponse> fetchServices({
    required GetRequestedServicesRequest request,
  }) async {
    final repo = ref.read(requestedServicesRepositoryProvider);
    return await repo.getAllRequestedServices(request: request);
  }

  Future<void> invalidatePaginatedList(String status) async {
    // This method is for general invalidation, not for specific filtered refresh.
    // The UI should call paginatedRequestedServicesProvider(status).notifier.refresh() directly.
    ref.invalidate(paginatedRequestedServicesProvider(status));
    state = const AsyncValue.data(null);
  }

  Future<GetRsCountsResponse> getStatusCounts({
    required GetRsCountsRequest request,
  }) async {
    return await ref
        .read(requestedServicesRepositoryProvider)
        .getRsCounts(request: request);
  }

  Future<void> onLeaveAReviewClicked({
    required String serviceId,
    required int rating,
    required bool deliveredOnBudget,
    required bool deliveredOnTime,
    required String comment,
  }) async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard(
      () => ref
          .read(requestedServicesRepositoryProvider)
          .leaveJobReview(
            request: PostJobReviewRequest(
              jobId: serviceId,
              rating: rating,
              deliveredOnBudget: deliveredOnBudget,
              deliveredOnTime: deliveredOnTime,
              comment: comment,
            ),
          ),
    );

    if (result.hasError) {
      state = AsyncError(result.error!, result.stackTrace!);
      return;
    }

    state = const AsyncData(null); // Indicate success
  }
}
