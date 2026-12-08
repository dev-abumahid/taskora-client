import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/job_model.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/jobs_query_params.dart';
import 'package:dio/dio.dart';

final jobsProvider = FutureProvider.autoDispose
    .family<JobResponse, JobsQueryParams>((ref, params) async {
      try {
        final response = await ApiClient.instance.get(
          AppEndpoints.jobsExplore,
          queryParameters: params.toQueryParams(),
        );

        if (response.statusCode == 200 && response.data['success'] == true) {
          return JobResponse.fromJson(response.data['data']);
        } else {
          throw Exception('Failed to load jobs');
        }
      } on DioException catch (e) {
        // 401 means the endpoint requires auth — return empty list so the
        // landing page / browse page gracefully shows no cards instead of an error.
        if (e.response?.statusCode == 401) {
          return JobResponse(
            items: [],
            total: 0,
            page: 1,
            limit: params.limit,
            totalPages: 0,
          );
        }
        throw Exception(e.message ?? 'Failed to load jobs');
      }
    });
