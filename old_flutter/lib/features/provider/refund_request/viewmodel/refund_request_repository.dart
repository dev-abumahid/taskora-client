import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests/get_refund_requests_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests/get_refund_requests_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests_detail/get_refund_requests_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests_detail/get_refund_requests_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/patch_reject_refund_requests/patch_reject_refund_requests_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/patch_reject_refund_requests/patch_reject_refund_requests_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/post_process_refund_requests/post_process_refund_requests_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/post_process_refund_requests/post_process_refund_requests_response.dart';

final refundRequestRepositoryProvider = Provider<RefundRequestRepository>(
  (ref) => RefundRequestRepository(),
);

class RefundRequestRepository {
  Future<GetRefundRequestsResponse> getRefundRequests({
    required GetRefundRequestsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerRefundRequests,
        queryParameters: request.toJson(),
      );

      debugPrint('Get Refund Requests Success: ${response.data}');

      return GetRefundRequestsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      // return GetRefundRequestsResponse.fromJson({
      //   "success": true,
      //   "statusCode": 200,
      //   "message": "Success",
      //   "timestamp": DateTime.now().toIso8601String(),
      //   "data": {
      //     "items": [
      //       {
      //         "id": "uuid",
      //         "jobTitle": "Lawn Mowing",
      //         "clientName": "Jane Smith",
      //         "reason": "poor_service_quality",
      //         "amount": 150,
      //         "status": "pending",
      //         "createdAt": "2024-05-10T12:00:00Z",
      //       },
      //     ],
      //     "total": 1,
      //     "page": 1,
      //     "limit": 10,
      //     "totalPages": 1,
      //   },
      // });
    } catch (e) {
      debugPrint('Repository Error (getRefundRequests): $e');
      rethrow;
    }
  }

  Future<GetRefundRequestsDetailResponse> getRefundRequestsDetail({
    required GetRefundRequestsDetailsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        '${AppEndpoints.providerRefundRequests}/${request.id}',
      );

      debugPrint('Get Refund Requests Detail Success: ${response.data}');

      return GetRefundRequestsDetailResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      // return GetRefundRequestsDetailResponse.fromJson({
      //   "success": true,
      //   "statusCode": 200,
      //   "message": "Success",
      //   "timestamp": DateTime.now().toIso8601String(),
      //   "data": {
      //     "id": "uuid",
      //     "paymentId": "uuid",
      //     "job": {
      //       "title": "Lawn Mowing",
      //       "description": "Weekly lawn mowing service...",
      //       "locationText": "12 Park St, Sydney NSW",
      //       "category": {"id": "uuid", "name": "Gardening"},
      //     },
      //     "client": {
      //       "name": "Jane Smith",
      //       "email": "jane@example.com",
      //       "avatarUrl": "https://...",
      //     },
      //     "reason": "poor_service_quality",
      //     "comments":
      //         "Provider arrived 2 hours late and left without finishing.",
      //     "amount": 15000,
      //     "status": "pending",
      //     "attachments": ["https://storage.example.com/evidence/photo1.jpg"],
      //     "createdAt": "2026-05-10T12:00:00Z",
      //   },
      // });
    } catch (e) {
      debugPrint('Repository Error (getRefundRequestsDetail): $e');
      rethrow;
    }
  }

  Future<PatchRejectRefundRequestsResponse> patchRejectRefundRequests({
    required PatchRejectRefundRequestsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.patch(
        AppEndpoints.providerRefundRequestsReject.replaceFirst(
          '{id}',
          request.id,
        ),
        data: request.toJson(),
      );

      debugPrint('Reject Refund Request Success: ${response.data}');

      return PatchRejectRefundRequestsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (patchRejectRefundRequests): $e');
      rethrow;
    }
  }

  Future<PostProcessRefundRequestsResponse> postProcessRefundRequests({
    required PostProcessRefundRequestsRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.providerProcessRefundRequests.replaceFirst(
          '{paymentId}',
          request.paymentId,
        ),
      );

      debugPrint('Process Refund Request Success: ${response.data}');

      return PostProcessRefundRequestsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (postProcessRefundRequests): $e');
      rethrow;
    }
  }
}
