import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../payment/model/get_payment_services/get_payment_services_request.dart';
import '../../../../payment/model/get_payment_services/get_payment_services_response_data.dart';
import '../../../../payment/viewmodel/payment_service_repository.dart';
import 'payment_state.dart';

final paymentProvider = AsyncNotifierProvider<PaymentViewModel, PaymentState>(
  () => PaymentViewModel(),
);

class PaymentViewModel extends AsyncNotifier<PaymentState> {
  int page = 1;
  int total = 0;
  final limit = 10;

  @override
  FutureOr<PaymentState> build() {
    return PaymentState();
  }

  void setFilter(String filter) {
    state = AsyncData(
      state.value!.copyWith(items: <ServicePaymentInfoItem>[], filter: filter),
    );
  }

  void resetPagination() {
    page = 1;
    total = 0;

    state = AsyncData(state.value!.copyWith(items: <ServicePaymentInfoItem>[]));
  }

  Future<void> fetchPaymentServices(GetPaymentServicesRequest request) async {
    state = AsyncLoading();

    final result = await AsyncValue.guard(
      () => ref
          .read(paymentServiceRepositoryProvider)
          .getPaymentServices(request: request),
    );

    final services = result.value?.data.items ?? <ServicePaymentInfoItem>[];
    state = AsyncData(state.value!.copyWith(items: services));

    total = result.value?.data.total ?? 0;
    if (total > state.value!.items.length) page++;
  }

  Future<void> fetchPaymentServicesMore(
    GetPaymentServicesRequest request,
  ) async {
    state = AsyncData(state.value!.copyWith(isLoading: true));

    final result = await AsyncValue.guard(
      () => ref
          .read(paymentServiceRepositoryProvider)
          .getPaymentServices(request: request),
    );

    final services = state.value?.items ?? <ServicePaymentInfoItem>[];
    final newServices = result.value?.data.items ?? <ServicePaymentInfoItem>[];
    final allServices = <ServicePaymentInfoItem>[...services, ...newServices];

    state = AsyncData(
      state.value!.copyWith(items: allServices, isLoading: false),
    );

    total = result.value?.data.total ?? 0;
    if (total > state.value!.items.length) page++;
  }
}
