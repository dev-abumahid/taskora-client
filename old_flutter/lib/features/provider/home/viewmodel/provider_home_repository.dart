import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/model/get_job_details/get_job_details_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/model/get_jobs/get_jobs_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/model/get_jobs/get_jobs_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/viewmodel/provider_home_viewmodel.dart';

final providerHomeRepositoryProvider =
    AsyncNotifierProvider<ProviderHomeViewmodel, ProviderHomeState>(
      ProviderHomeViewmodel.new,
    );

class ProviderHomeRepository {
  Future<GetJobsResponse> getFeedJobs({required GetJobsRequest request}) async {
    try {
      final response = await ApiClient.instance.get(AppEndpoints.jobs);
      debugPrint('Get Jobs Success: ${response.data}');
      return GetJobsResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Repository Error (getAllBidsFromJob): $e');
      rethrow;
    }
  }

  Future<GetJobDetailsResponse> getFeedJobDetails({
    required String jobId,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.jobDetail.replaceAll('{id}', jobId),
      );
      debugPrint('Get Job Details Success: ${response.data}');
      return GetJobDetailsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getAllBidsFromJob): $e');
      rethrow;
    }
  }
}
