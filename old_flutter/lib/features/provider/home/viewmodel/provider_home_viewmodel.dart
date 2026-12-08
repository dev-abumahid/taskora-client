import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/model/get_job_details/get_job_details_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/model/get_jobs/get_jobs_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/model/get_jobs/get_jobs_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/viewmodel/provider_home_repository.dart';

final providerHomeRepositoryProvider = Provider<ProviderHomeRepository>(
  (ref) => ProviderHomeRepository(),
);

class ProviderHomeState extends Equatable {
  final GetJobsResponse? getJobsResponse;
  final GetJobDetailsResponse? getJobDetailsResponse;

  const ProviderHomeState({
    required this.getJobsResponse,
    required this.getJobDetailsResponse,
  });

  factory ProviderHomeState.initial() => const ProviderHomeState(
    getJobsResponse: null,
    getJobDetailsResponse: null,
  );

  ProviderHomeState copyWith({
    GetJobsResponse? getJobsResponse,
    GetJobDetailsResponse? getJobDetailsResponse,
  }) => ProviderHomeState(
    getJobsResponse: getJobsResponse ?? this.getJobsResponse,
    getJobDetailsResponse: getJobDetailsResponse ?? this.getJobDetailsResponse,
  );

  @override
  List<Object?> get props => [getJobsResponse, getJobDetailsResponse];
}

class ProviderHomeViewmodel extends AsyncNotifier<ProviderHomeState> {
  @override
  Future<ProviderHomeState> build() async => ProviderHomeState.initial();

  Future<void> getFeedJobs({required GetJobsRequest request}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final response = await ref
          .read(providerHomeRepositoryProvider)
          .getFeedJobs(request: request);
      return state.requireValue.copyWith(getJobsResponse: response);
    });
  }

  Future<void> getFeedJobDetails({required String jobId}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final response = await ref
          .read(providerHomeRepositoryProvider)
          .getFeedJobDetails(jobId: jobId);
      return state.requireValue.copyWith(getJobDetailsResponse: response);
    });
  }
}
