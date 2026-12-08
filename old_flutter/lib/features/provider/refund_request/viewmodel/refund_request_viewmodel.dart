import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests/get_refund_requests_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests/get_refund_requests_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests/get_refund_requests_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests_detail/get_refund_requests_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests_detail/get_refund_requests_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/patch_reject_refund_requests/patch_reject_refund_requests_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/patch_reject_refund_requests/patch_reject_refund_requests_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/post_process_refund_requests/post_process_refund_requests_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/post_process_refund_requests/post_process_refund_requests_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/viewmodel/refund_request_repository.dart';

final refundRequestViewModelProvider =
    AsyncNotifierProvider<RefundRequestViewModel, List<RefundRequest>>(
      RefundRequestViewModel.new,
    );

final refundRequestLoadingMoreProvider = StateProvider<bool>((ref) => false);

class RefundRequestViewModel extends AsyncNotifier<List<RefundRequest>> {
  int _page = 1;
  bool _hasMore = true;
  String? _currentStatus;
  static const int _limit = AppConstants.defaultLimitSize;

  bool get hasMore => _hasMore;
  String? get currentStatus => _currentStatus;

  @override
  Future<List<RefundRequest>> build() async {
    return await getRefundRequests();
  }

  Future<List<RefundRequest>> getRefundRequests({String? status}) async {
    _currentStatus = status;
    _page = 1;
    _hasMore = true;

    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      final response = await ref
          .read(refundRequestRepositoryProvider)
          .getRefundRequests(
            request: GetRefundRequestsRequest(
              status: _currentStatus,
              page: _page,
              limit: _limit,
            ),
          );
      _hasMore = response.data.items.length >= _limit;
      return response.data.items;
    });

    state = result.whenData((value) => value);
    return state.value ?? [];
  }

  Future<void> loadMoreRefundRequests() async {
    if (ref.read(refundRequestLoadingMoreProvider) ||
        !_hasMore ||
        state.isLoading) {
      return;
    }

    ref.read(refundRequestLoadingMoreProvider.notifier).state = true;

    try {
      final nextPage = _page + 1;
      final response = await ref
          .read(refundRequestRepositoryProvider)
          .getRefundRequests(
            request: GetRefundRequestsRequest(
              status: _currentStatus,
              page: nextPage,
              limit: _limit,
            ),
          );

      final newItems = response.data.items;
      _page = nextPage;
      _hasMore = newItems.length >= _limit;

      final currentItems = state.value ?? [];
      state = AsyncData([...currentItems, ...newItems]);
    } catch (e) {
      // Keep existing data on error
    } finally {
      ref.read(refundRequestLoadingMoreProvider.notifier).state = false;
    }
  }

  Future<GetRefundRequestsDetailResponse> getRefundRequestsDetail({
    required GetRefundRequestsDetailsRequest request,
  }) async {
    return await ref
        .read(refundRequestRepositoryProvider)
        .getRefundRequestsDetail(request: request);
  }

  Future<PatchRejectRefundRequestsResponse> rejectRefundRequest({
    required PatchRejectRefundRequestsRequest request,
  }) async {
    try {
      final response = await ref
          .read(refundRequestRepositoryProvider)
          .patchRejectRefundRequests(request: request);

      // Refresh the list seamlessly preserving active filter tab
      await getRefundRequests(status: _currentStatus);

      return response;
    } catch (e) {
      // Re-throw so the UI page catches it for SnackBar display
      // DO NOT set state = AsyncError, as that replaces your list state in the UI!
      rethrow;
    }
  }

  Future<PostProcessRefundRequestsResponse> processRefundRequest({
    required PostProcessRefundRequestsRequest request,
  }) async {
    try {
      final response = await ref
          .read(refundRequestRepositoryProvider)
          .postProcessRefundRequests(request: request);

      // Refresh the list seamlessly preserving active filter tab
      await getRefundRequests(status: _currentStatus);

      return response;
    } catch (e) {
      // Re-throw so the UI page catches it for SnackBar display
      // DO NOT set state = AsyncError, as that replaces your list state in the UI!
      rethrow;
    }
  }
}
