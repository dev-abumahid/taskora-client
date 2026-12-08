import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/delete_job/delete_job_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/delete_job/delete_job_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_service_detail/get_service_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_service_detail/get_service_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_cancel_subscription/post_cancel_subscription_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_cancel_subscription/post_cancel_subscription_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/put_update_service_detail/put_update_service_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/put_update_service_detail/put_update_service_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_job_review/post_job_review_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_job_review/post_job_review_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_refund_request/post_refund_request_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_refund_request/post_refund_request_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_cancel_service_preview/get_cancel_service_preview_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_cancel_service_preview/get_cancel_service_preview_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_cancel_service/post_cancel_service_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_cancel_service/post_cancel_service_response.dart';

final editServiceRepositoryProvider = Provider<ServiceRepository>(
  (ref) => ServiceRepository(),
);

class ServiceRepository {
  Future<GetServiceDetailResponse> getJobDetail({
    required GetServiceDetailRequest request,
  }) async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      final response = await ApiClient.instance.get(
        AppEndpoints.jobDetail.replaceAll('{id}', request.id),
      );

      debugPrint('Get Job Success: ${response.data}');

      return GetServiceDetailResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getJobDetail): $e');
      rethrow;
    }
  }

  Future<PutUpdateServiceDetailResponse> updateJobDetail({
    required PutUpdateServiceDetailRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.put(
        AppEndpoints.jobDetail.replaceAll('{id}', request.id),
        data: request.toJson(),
      );

      debugPrint('Update Job Success: ${response.data}');

      return PutUpdateServiceDetailResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (updateJobDetail): $e');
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

  Future<PostCancelSubscriptionResponse> cancelJobSubscription({
    required PostCancelSubscriptionRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.cancelSubscriptionService.replaceAll('{id}', request.id),
        data: request.toJson(),
      );

      debugPrint('Cancel Subscription Success: ${response.data}');

      return PostCancelSubscriptionResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (cancelJobSubscription): $e');
      rethrow;
    }
  }

  Future<PostRefundRequestResponse> requestRefund({
    required PostRefundRequestRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.requestRefund,
        data: request.toJson(),
      );

      debugPrint('Request Refund Success: ${response.data}');

      return PostRefundRequestResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (requestRefund): $e');
      rethrow;
    }
  }

  Future<GetCancelServicePreviewResponse> getCancelServicePreview({
    required GetCancelServicePreviewRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.cancelServicePreview.replaceAll('{id}', request.id),
      );

      debugPrint('Get Cancel Preview Success: ${response.data}');

      return GetCancelServicePreviewResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getCancelServicePreview): $e');
      rethrow;
    }
  }

  Future<PostCancelServiceResponse> cancelService({
    required PostCancelServiceRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.cancelService.replaceAll('{id}', request.id),
      );

      debugPrint('Cancel Service Success: ${response.data}');

      return PostCancelServiceResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (cancelService): $e');
      rethrow;
    }
  }

  Future<DeleteJobResponse> deleteJob({
    required DeleteJobRequest request,
  }) async {
    try {
      // If your API uses the DELETE HTTP method, change .post to .delete
      final response = await ApiClient.instance.delete(
        AppEndpoints.jobDetail.replaceAll('{id}', request.jobID),
      );

      debugPrint('Delete Job Success: ${response.data}');

      return DeleteJobResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Repository Error (deleteJob): $e');
      rethrow;
    }
  }
}
