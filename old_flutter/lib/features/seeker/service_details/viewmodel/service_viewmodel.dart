import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/delete_job/delete_job_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/delete_job/delete_job_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_service_detail/get_service_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_service_detail/get_service_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/viewmodel/requested_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_cancel_subscription/post_cancel_subscription_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/put_update_service_detail/put_update_service_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/put_update_service_detail/put_update_service_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_job_review/post_job_review_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_refund_request/post_refund_request_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_cancel_service_preview/get_cancel_service_preview_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_cancel_service_preview/get_cancel_service_preview_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_cancel_service/post_cancel_service_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_cancel_service/post_cancel_service_response.dart';

/// ViewModel for mutations / actions (edit, refresh list)
final serviceDetailViewModelProvider =
    AsyncNotifierProvider<ServiceDetailViewModel, void>(
      ServiceDetailViewModel.new,
    );

/// Family provider for fetching service detail by ID
final serviceDetailProvider =
    FutureProvider.family<GetServiceDetailResponse?, String>((
      ref,
      serviceId,
    ) async {
      final viewModel = ref.read(serviceDetailViewModelProvider.notifier);
      return viewModel.getServiceDetail(serviceId: serviceId);
    });

class ServiceDetailViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// Fetch one service detail by ID
  Future<GetServiceDetailResponse?> getServiceDetail({
    required String serviceId,
  }) async {
    return ref
        .read(editServiceRepositoryProvider)
        .getJobDetail(request: GetServiceDetailRequest(id: serviceId));
  }

  /// Update service detail and refresh relevant providers
  Future<void> onEditJobDone({
    required String serviceId,
    required PutUpdateServiceDetailRequest request,
  }) async {
    state = const AsyncLoading();

    try {
      await ref
          .read(editServiceRepositoryProvider)
          .updateJobDetail(request: request);

      // Invalidate details and list
      ref.invalidate(serviceDetailProvider(serviceId));
      ref.invalidate(requestedServicesViewModelProvider);

      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Cancel a job subscription and refresh relevant providers
  Future<void> onCancelSubscriptionClicked({
    required String serviceId,
    required String reason,
    String? customReason,
  }) async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard(
      () => ref
          .read(editServiceRepositoryProvider)
          .cancelJobSubscription(
            request: PostCancelSubscriptionRequest(
              id: serviceId,
              reason: reason,
              customReason: customReason,
            ),
          ),
    );

    if (result.hasError) {
      state = AsyncError(result.error!, result.stackTrace!);
      return;
    }

    // Refresh current service detail screen & list
    ref.invalidate(serviceDetailProvider(serviceId));
    ref.invalidate(requestedServicesViewModelProvider);

    state = const AsyncData(null);
  }

  /// Submit a job review and refresh relevant providers
  Future<void> onLeaveAReviewClicked({
    required String serviceId,
    required int rating,
    required bool deliveredOnBudget,
    required bool deliveredOnTime,
    required String comment,
  }) async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard(
      () => ref
          .read(editServiceRepositoryProvider)
          .leaveJobReview(
            request: PostJobReviewRequest(
              jobId: serviceId,
              rating: rating,
              deliveredOnBudget: deliveredOnBudget,
              deliveredOnTime: deliveredOnTime,
              comment: comment,
            ),
          ),
    );

    if (result.hasError) {
      state = AsyncError(result.error!, result.stackTrace!);
      throw result.error!;
    }

    // Refresh service detail to display the newly submitted review
    ref.invalidate(serviceDetailProvider(serviceId));

    state = const AsyncData(null);
  }

  /// Submit a refund request and refresh relevant providers
  Future<void> onSubmitRefundRequest({
    required String serviceId,
    required String reason,
    required String comments,
    required List<String> evidenceUrls,
  }) async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard(
      () => ref
          .read(editServiceRepositoryProvider)
          .requestRefund(
            request: PostRefundRequestRequest(
              jobId: serviceId,
              reason: reason,
              comments: comments,
              evidenceUrls: evidenceUrls,
            ),
          ),
    );

    if (result.hasError) {
      state = AsyncError(result.error!, result.stackTrace!);
      return;
    }

    // Refresh service detail to update refund status
    ref.invalidate(serviceDetailProvider(serviceId));
    ref.invalidate(requestedServicesViewModelProvider);

    state = const AsyncData(null);
  }

  /// Get preview of cancellation fees and refund amounts
  Future<GetCancelServicePreviewResponse> getCancelServicePreview({
    required GetCancelServicePreviewRequest request,
  }) async {
    return ref
        .read(editServiceRepositoryProvider)
        .getCancelServicePreview(request: request);
  }

  /// Confirm cancellation of a service
  Future<PostCancelServiceResponse> cancelService({
    required PostCancelServiceRequest request,
  }) async {
    state = const AsyncLoading();

    try {
      final response = await ref
          .read(editServiceRepositoryProvider)
          .cancelService(request: request);

      // Invalidate service details and requested services list
      ref.invalidate(serviceDetailProvider(request.id));
      ref.invalidate(requestedServicesViewModelProvider);

      state = const AsyncData(null);
      return response;
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }

  /// Delete job and refresh relevant providers
  Future<DeleteJobResponse> deleteJob({
    required String serviceId,
    required DeleteJobRequest request,
  }) async {
    state = const AsyncLoading();

    try {
      final response = await ref
          .read(editServiceRepositoryProvider)
          .deleteJob(request: request);

      if (response.success) {
        // Invalidate read-only family provider & main dashboard list
        ref.invalidate(serviceDetailProvider(serviceId));
        ref.invalidate(requestedServicesViewModelProvider);
      }

      state = const AsyncData(null);
      return response;
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }
}
