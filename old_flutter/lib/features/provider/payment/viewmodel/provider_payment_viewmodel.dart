import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/model/provider_payment_item.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/model/provider_payment_list_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/model/provider_payment_list_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/model/provider_payment_summary.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/viewmodel/provider_payment_repository.dart';

// ── Summary ───────────────────────────────────────────────────────────────────
final providerPaymentSummaryProvider = FutureProvider<ProviderPaymentSummary>((
  ref,
) async {
  return await ref.read(providerPaymentRepositoryProvider).getSummary();
});

// ── List (Existing for Web Compatibility) ─────────────────────────────────────
// Family arg format: "status|search"  e.g. "paid|kitchen"
// status alone:       "paid|"
final providerPaymentListProvider =
    FutureProvider.family<ProviderPaymentListResponse, String>((ref, key) {
      final parts = key.split('|');
      final status = parts[0];
      final search = parts.length > 1 ? parts[1] : '';
      return ref
          .read(providerPaymentRepositoryProvider)
          .getList(
            request: ProviderPaymentListRequest(
              status: status.isEmpty ? null : status,
              search: search.isEmpty ? null : search,
            ),
          );
    });

// ── Paginated List (For Mobile & Web) ─────────────────────────────────────────
final providerPaymentListViewModelProvider =
    AsyncNotifierProvider.family<
      ProviderPaymentListViewModel,
      List<ProviderPaymentItem>,
      String
    >((status) => ProviderPaymentListViewModel(status));

final providerPaymentLoadingMoreProvider = StateProvider.family<bool, String>(
  (ref, status) => false,
);

class ProviderPaymentListViewModel
    extends AsyncNotifier<List<ProviderPaymentItem>> {
  final String initialStatus;

  ProviderPaymentListViewModel(this.initialStatus);

  int _page = 1;
  bool _hasMore = true;
  String? _currentSearch;
  static const int _limit = AppConstants.defaultLimitSize;

  bool get hasMore => _hasMore;
  String get status => initialStatus;

  @override
  Future<List<ProviderPaymentItem>> build() async {
    return await getPayments(status: initialStatus);
  }

  Future<List<ProviderPaymentItem>> getPayments({
    String? status,
    String? search,
  }) async {
    final effectiveStatus = status ?? initialStatus;
    _currentSearch = search;
    _page = 1;
    _hasMore = true;

    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      final response = await ref
          .read(providerPaymentRepositoryProvider)
          .getList(
            request: ProviderPaymentListRequest(
              status: effectiveStatus,
              search: _currentSearch,
              page: _page,
              limit: _limit,
            ),
          );
      _hasMore = response.data.length >= _limit;
      return response.data;
    });

    state = result.whenData((value) => value);
    return state.value ?? [];
  }

  Future<void> loadMorePayments() async {
    if (ref.read(providerPaymentLoadingMoreProvider(initialStatus)) ||
        !_hasMore ||
        state.isLoading) {
      return;
    }

    ref.read(providerPaymentLoadingMoreProvider(initialStatus).notifier).state =
        true;

    try {
      final nextPage = _page + 1;
      final response = await ref
          .read(providerPaymentRepositoryProvider)
          .getList(
            request: ProviderPaymentListRequest(
              status: initialStatus,
              search: _currentSearch,
              page: nextPage,
              limit: _limit,
            ),
          );

      final newItems = response.data;
      _page = nextPage;
      _hasMore = newItems.length >= _limit;

      final currentItems = state.value ?? [];
      state = AsyncData([...currentItems, ...newItems]);
    } catch (e) {
      // Keep existing data on error
    } finally {
      ref
          .read(providerPaymentLoadingMoreProvider(initialStatus).notifier)
          .state = false;
    }
  }
}
