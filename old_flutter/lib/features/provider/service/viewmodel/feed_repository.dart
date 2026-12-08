import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/feed_detail/feed_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/get_feed/get_feed_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/get_feed/get_feed_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/submit_bid/submit_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/submit_bid/submit_bid_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/submit_bid/update_bid_request.dart';

final feedRepositoryProvider = Provider<FeedRepository>(
  (ref) => FeedRepository(),
);

class FeedRepository {
  Future<List<FeedItem>> getFeed({required GetFeedRequest request}) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.jobsFeed,
        queryParameters: request.toQueryParams(),
      );

      debugPrint('Get Feed Success: ${response.data}');

      final raw = response.data;
      List<dynamic>? itemsList;

      if (raw is List) {
        itemsList = raw;
      } else if (raw is Map<String, dynamic>) {
        final inner = raw['data'];
        if (inner is List) {
          itemsList = inner;
        } else if (inner is Map<String, dynamic>) {
          // Wrapped: { data: { items: [...] } }
          final nested = inner['items'];
          if (nested is List) itemsList = nested;
        } else {
          final direct = raw['items'];
          if (direct is List) itemsList = direct;
        }
      }

      return (itemsList ?? [])
          .map((e) => FeedItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Repository Error (getFeed): $e');
      rethrow;
    }
  }

  Future<FeedDetailResponse> getJobDetail({required String jobId}) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.jobDetail.replaceAll('{id}', jobId),
      );

      debugPrint('Get Feed Job Detail Success: ${response.data}');

      return FeedDetailResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Repository Error (getJobDetail): $e');
      rethrow;
    }
  }

  Future<SubmitBidResponse> submitBid({
    required SubmitBidRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.submitBid.replaceAll('{id}', request.jobId),
        data: request.toJson(),
      );

      debugPrint('Submit Bid Success: ${response.data}');

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return SubmitBidResponse.fromJson(data);
      }
      return const SubmitBidResponse(
        success: true,
        statusCode: 201,
        message: 'Bid submitted successfully',
      );
    } catch (e) {
      debugPrint('Repository Error (submitBid): $e');
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map<String, dynamic> && data['message'] != null) {
          throw Exception(data['message'].toString());
        }
      }
      rethrow;
    }
  }

  Future<bool> updateBid({required UpdateBidRequest request}) async {
    try {
      await ApiClient.instance.patch(
        AppEndpoints.updateBid.replaceAll('{id}', request.bidId),
        data: request.toJson(),
      );
      return true;
    } catch (e) {
      debugPrint('Repository Error (updateBid): $e');
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map<String, dynamic> && data['message'] != null) {
          throw Exception(data['message'].toString());
        }
      }
      rethrow;
    }
  }
}
