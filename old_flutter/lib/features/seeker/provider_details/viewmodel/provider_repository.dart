import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/get_provider_detail/get_provider_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/get_provider_detail/get_provider_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/get_provider_reviews/provider_review.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/post_book_provider/post_book_provider_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/post_book_provider/post_book_provider_response.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

final providerRepositoryProvider = Provider<ProviderRepository>(
  (ref) => ProviderRepository(),
);

class ProviderRepository {
  Future<GetProviderDetailResponse> getProviderDetails({
    required GetProviderDetailRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerById.replaceAll('{id}', request.id),
      );

      debugPrint('Get Provider Detail Success: ${response.data}');

      return GetProviderDetailResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getProviderDetails): $e');
      rethrow;
    }
  }

  Future<PostBookProviderResponse> bookProvider({
    required PostBookProviderRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.bookProvider,
        data: request.toJson(),
      );

      debugPrint('Book Provider Success: ${response.data}');

      return PostBookProviderResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (bookProvider): $e');
      rethrow;
    }
  }

  /// GET /api/reviews/provider/{providerId}
  Future<List<ProviderReview>> getProviderReviews({
    required String providerId,
    int page = 1,
    int limit = AppConstants.defaultLimitSize,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerReviews.replaceFirst('{providerId}', providerId),
        queryParameters: {'page': page, 'limit': limit, 'order': 'DESC'},
      );

      debugPrint('Get Provider Reviews Success: ${response.data}');

      final body = response.data;
      List<dynamic> items;
      if (body is List) {
        items = body;
      } else if (body is Map<String, dynamic>) {
        final data = body['data'];
        if (data is List) {
          items = data;
        } else if (data is Map<String, dynamic>) {
          items = data['items'] as List? ?? [];
        } else {
          items = body['items'] as List? ?? [];
        }
      } else {
        items = [];
      }

      return items
          .map((e) => ProviderReview.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Repository Error (getProviderReviews): $e');
      rethrow;
    }
  }
}
