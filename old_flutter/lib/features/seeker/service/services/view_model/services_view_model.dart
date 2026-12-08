import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../posted_tasks/model/get_requested_services/get_requested_services_request.dart';
import '../../../posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';
import '../../../posted_tasks/viewmodel/requested_services_repository.dart';
import 'my_request_state.dart';

final servicesProvider =
    AsyncNotifierProvider<ServicesViewModel, MyRequestState>(
      () => ServicesViewModel(),
    );

class ServicesViewModel extends AsyncNotifier<MyRequestState> {
  final limit = 10;
  int page = 1;
  int total = 0;

  @override
  FutureOr<MyRequestState> build() {
    return MyRequestState();
  }

  void setFilter(String filter) {
    state = AsyncData(
      state.value!.copyWith(data: <ServiceItem>[], filter: filter),
    );
  }

  Future<void> fetchMyRequests(GetRequestedServicesRequest request) async {
    state = AsyncLoading();

    final result = await AsyncValue.guard(
      () => ref
          .read(requestedServicesRepositoryProvider)
          .getAllRequestedServices(request: request),
    );

    final newData = result.value?.data.items ?? <ServiceItem>[];

    state = AsyncData(state.value!.copyWith(data: newData));

    total = result.value?.data.total ?? 0;
    if (total > state.value!.data.length) page++;
  }

  Future<void> fetchMyRequestsMore(GetRequestedServicesRequest request) async {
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
}
