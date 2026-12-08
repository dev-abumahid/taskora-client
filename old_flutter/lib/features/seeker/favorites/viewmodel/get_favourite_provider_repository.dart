import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/get_favourite_provider/get_favourite_provider_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/get_favourite_provider/get_favourite_provider_response.dart';

final getFavouriteProviderRepositoryProvider =
    Provider<GetFavouriteProviderRepository>(
      (ref) => GetFavouriteProviderRepository(),
    );

class GetFavouriteProviderRepository {
  Future<GetFavouriteProviderResponse> getAllFavouriteProvider({
    required GetFavouriteProviderRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.seekerFavourite,
        queryParameters: request.toQueryParamsJson(),
      );

      debugPrint('Get Favourite Provider Success: ${response.data}');

      return GetFavouriteProviderResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getAllFavouriteProvider): $e');
      rethrow;
    }
  }
}
