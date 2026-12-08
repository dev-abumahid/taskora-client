import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_requested_services/get_requested_services_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_requested_services/get_requested_services_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_rs_counts/get_rs_counts_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_rs_counts/get_rs_counts_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_job_review/post_job_review_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_job_review/post_job_review_response.dart';

final requestedServicesRepositoryProvider =
    Provider<RequestedServicesRepository>(
      (ref) => RequestedServicesRepository(),
    );

class RequestedServicesRepository {
  Future<GetRequestedServicesResponse> getAllRequestedServices({
    required GetRequestedServicesRequest request,
  }) async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      final response = await ApiClient.instance.get(
        AppEndpoints.myRequestsServices,
        queryParameters: request.toQueryParamsJson(),
      );

      debugPrint('Get Requested Services Success: ${response.data}');

      return GetRequestedServicesResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getAllRequestedServices): $e');
      rethrow;
    }
  }

  Future<GetRsCountsResponse> getRsCounts({
    required GetRsCountsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.myRequestsServicesCount,
      );

      debugPrint('Get RS Counts Success: ${response.data}');

      return GetRsCountsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getRsCounts): $e');
      rethrow;
    }
  }

  Future<PostJobReviewResponse> leaveJobReview({
    required PostJobReviewRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.leaveJobReview,
        data: request.toJson(),
      );

      debugPrint('Post Job Review Success: ${response.data}');

      return PostJobReviewResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (leaveJobReview): $e');
      rethrow;
    }
  }
}
