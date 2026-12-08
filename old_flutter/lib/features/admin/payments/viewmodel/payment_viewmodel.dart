import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/admin/payments/model/get_payment_summary/get_payment_summary_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/payments/model/get_payments_list/get_payments_list_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/payments/model/get_payments_list/get_payments_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/payments/viewmodel/payment_repository.dart';

final paymentSummaryViewModelProvider =
    AsyncNotifierProvider<
      PaymentSummaryViewModel,
      GetPaymentSummaryResponseData?
    >(PaymentSummaryViewModel.new);

class PaymentSummaryViewModel
    extends AsyncNotifier<GetPaymentSummaryResponseData?> {
  @override
  Future<GetPaymentSummaryResponseData?> build() async {
    return _fetchSummary();
  }

  Future<GetPaymentSummaryResponseData?> _fetchSummary() async {
    final repo = ref.read(paymentRepositoryProvider);
    final res = await repo.fetchPaymentSummary();
    return res.data;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchSummary());
  }
}

final paymentListViewModelProvider =
    AsyncNotifierProvider<PaymentListViewModel, GetPaymentsListResponseData?>(
      PaymentListViewModel.new,
    );

class PaymentListViewModel extends AsyncNotifier<GetPaymentsListResponseData?> {
  GetPaymentsListRequest _filters = GetPaymentsListRequest(
    limit: AppConstants.defaultLimitSize,
  );

  GetPaymentsListRequest get filters => _filters;

  @override
  Future<GetPaymentsListResponseData?> build() async {
    return _fetchPayments();
  }

  Future<GetPaymentsListResponseData?> _fetchPayments() async {
    final repo = ref.read(paymentRepositoryProvider);
    final res = await repo.fetchPaymentsList(_filters);
    return res.data;
  }

  Future<void> updateFilters({
    int? page,
    String? type,
    int? month,
    int? week,
  }) async {
    int? nextMonth = month ?? _filters.month;
    int? nextWeek = week ?? _filters.week;

    // If a month is explicitly selected, clear the week filter.
    // If a week is explicitly selected, clear the month filter.
    if (month != null) {
      nextWeek = null;
    } else if (week != null) {
      nextMonth = null;
    }

    _filters = GetPaymentsListRequest(
      page: page ?? _filters.page,
      limit: _filters.limit,
      type: type ?? _filters.type,
      sortBy: _filters.sortBy,
      order: _filters.order,
      month: nextMonth,
      week: nextWeek,
    );
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchPayments());
  }

  Future<void> resetFilters() async {
    _filters = const GetPaymentsListRequest(
      limit: AppConstants.defaultLimitSize,
    );
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchPayments());
  }
}
