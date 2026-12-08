import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

import '../../../posted_tasks/model/get_requested_services/get_requested_services_request.dart';
import '../../../posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';
import '../../../posted_tasks/viewmodel/requested_services_repository.dart';
import 'active_bidding_state.dart';

final activeBiddingProvider =
    AsyncNotifierProvider<ActiveBiddingViewModel, ActiveBiddingState>(
      () => ActiveBiddingViewModel(),
    );

class ActiveBiddingViewModel extends AsyncNotifier<ActiveBiddingState> {
  int page = 1;
  int total = 0;
  final limit = AppConstants.defaultLimitSize;

  @override
  FutureOr<ActiveBiddingState> build() {
    return ActiveBiddingState();
  }

  Future<void> fetchServices(GetRequestedServicesRequest request) async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard(
      () => ref
          .read(requestedServicesRepositoryProvider)
          .getAllRequestedServices(request: request),
    );
    total = result.value?.data.total ?? 0;

    final newData = result.value?.data.items ?? <ServiceItem>[];
    state = AsyncData(state.value!.copyWith(data: newData));

    if (total > state.value!.data.length) page++;
  }

  Future<void> fetchServicesLoadMore(
    GetRequestedServicesRequest request,
  ) async {
    state = AsyncData(state.value!.copyWith(isLoading: true));

    final result = await AsyncValue.guard(
      () => ref
          .read(requestedServicesRepositoryProvider)
          .getAllRequestedServices(request: request),
    );

    final services = state.value?.data ?? <ServiceItem>[];
    final newServices = result.value?.data.items ?? <ServiceItem>[];
    final allServices = <ServiceItem>[...services, ...newServices];

    state = AsyncData(
      state.value!.copyWith(data: allServices, isLoading: false),
    );

    total = result.value?.data.total ?? 0;
    if (total > state.value!.data.length) page++;
  }

  void resetPagination() {
    page = 1;
    total = 0;

    state = AsyncData(state.value!.copyWith(data: <ServiceItem>[]));
  }
}
