import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_bid_counts/get_bid_counts_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_ms_counts/get_ms_counts_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/patch_job_status/patch_job_status_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/patch_job_status/patch_job_status_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_bids/get_my_bids_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_bids/get_my_bids_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_services/get_my_services_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_services/get_my_services_response.dart';

final myServicesRepositoryProvider = Provider<MyServicesRepository>(
  (ref) => MyServicesRepository(),
);

class MyServicesRepository {
  Future<GetMyServicesResponse> getMyServices({
    required GetMyServicesRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerMyServices,
        queryParameters: request.toQueryParamsJson(),
      );

      debugPrint('Get My Services Success: ${response.data}');

      return GetMyServicesResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getMyServices): $e');
      rethrow;
    }
  }

  Future<GetMyBidsResponse> getMyBids({
    required GetMyBidsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerMyBids,
        queryParameters: request.toQueryParamsJson(),
      );

      debugPrint('Get My Bids Success: ${response.data}');

      return GetMyBidsResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e, stackTrace) {
      debugPrint('Repository Error (getMyBids): $e');
      debugPrint('Stack Trace: $stackTrace');
      rethrow;
    }
  }

  Future<GetBidCountsResponse> getBidCounts() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerMyBidsCount,
      );

      debugPrint('Get Bid Counts Success: ${response.data}');

      return GetBidCountsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getBidCounts): $e');
      rethrow;
    }
  }

  Future<GetMsCountsResponse> getMsCounts() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providermyServicesCount,
      );

      debugPrint('Get MS Counts Success: ${response.data}');

      return GetMsCountsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getMsCounts): $e');
      rethrow;
    }
  }

  Future<PatchJobStatusResponse> patchJobStatus({
    required PatchJobStatusRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.patch(
        AppEndpoints.providerUpdateJobStatus.replaceFirst(
          '{id}',
          request.jobId,
        ),
        data: request.toJson(),
      );

      debugPrint('Patch Job Status Success: ${response.data}');

      return PatchJobStatusResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (patchJobStatus): $e');
      rethrow;
    }
  }
}
