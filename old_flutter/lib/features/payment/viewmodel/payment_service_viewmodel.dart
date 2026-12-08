import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_services/get_payment_services_request.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_services/get_payment_services_response.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_status_count/get_payment_status_count_request.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_status_count/get_payment_status_count_response.dart';
import 'package:service_marketplace_au_frontend/features/payment/viewmodel/payment_service_repository.dart';

// =========================================================================
// UI PURE PAGINATION STATE MODEL
// =========================================================================
class PaymentPaginationState {
  final List<dynamic> items;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;

  const PaymentPaginationState({
    required this.items,
    required this.currentPage,
    required this.hasReachedMax,
    this.isLoadingMore = false,
  });

  PaymentPaginationState copyWith({
    List<dynamic>? items,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return PaymentPaginationState(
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
final paymentServiceViewModelProvider =
    AsyncNotifierProvider<PaymentServiceViewModel, void>(
      PaymentServiceViewModel.new,
    );

/// Paginated Provider managed per status filter
final paginatedPaymentServicesProvider = AsyncNotifierProvider.autoDispose
    .family<PaginatedPaymentServicesNotifier, PaymentPaginationState, String>(
      (status) => PaginatedPaymentServicesNotifier(paymentStaus: status),
    );

// =========================================================================
// VIEWMODELS / NOTIFIERS
// =========================================================================

/// Dedicated Notifier managing progressive, infinitely scrolling list states
class PaginatedPaymentServicesNotifier
    extends AsyncNotifier<PaymentPaginationState> {
  final String paymentStaus;
  final int _perPageLimit = AppConstants.defaultLimitSize;

  PaginatedPaymentServicesNotifier({required this.paymentStaus});

  @override
  Future<PaymentPaginationState> build() async {
    return _fetchPaymentsPage(page: 1);
  }

  Future<PaymentPaginationState> _fetchPaymentsPage({required int page}) async {
    final repo = ref.read(paymentServiceRepositoryProvider);
    final request = GetPaymentServicesRequest(
      paymentStatus: paymentStaus,
      page: page,
      limit: _perPageLimit,
    );

    final response = await repo.getPaymentServices(request: request);
    final data = response.data;

    return PaymentPaginationState(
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
      final nextPageState = await _fetchPaymentsPage(page: nextPage);

      state = AsyncValue.data(
        PaymentPaginationState(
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
    state = await AsyncValue.guard(() => _fetchPaymentsPage(page: 1));
  }
}

class PaymentServiceViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// Retained Single Page Fetch (Falls back to defaults requested)
  Future<GetPaymentServicesResponse> fetchPaymentServices({
    required GetPaymentServicesRequest request,
  }) async {
    return await ref
        .read(paymentServiceRepositoryProvider)
        .getPaymentServices(request: request);
  }

  Future<void> refresh(String status) async {
    state = const AsyncValue.loading();
    ref.invalidate(paginatedPaymentServicesProvider(status));
    state = const AsyncValue.data(null);
  }

  Future<GetPaymentStatusCountResponse> getStatusCount({
    required GetPaymentStatusCountRequest request,
  }) async {
    return await ref
        .read(paymentServiceRepositoryProvider)
        .getPaymentStatusCount(request: request);
  }
}
