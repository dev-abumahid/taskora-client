import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/delete_remove_favourite/delete_remove_favourite_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/delete_remove_favourite/delete_remove_favourite_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/post_add_favourite/post_add_favourite_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/post_add_favourite/post_add_favourite_response.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';

final favoriteProviderRepository = Provider<FavoriteProviderRepository>(
  (Ref ref) => FavoriteProviderRepository(),
);

class FavoriteProviderRepository {
  Future<PostAddFavouriteResponse> addFavorite(
    PostAddFavouriteRequest request,
  ) async {
    try {
      final result = await ApiClient.instance.post(
        AppEndpoints.addFavoriteProvider(request.providerId),
      );

      return PostAddFavouriteResponse.fromJson(result.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<DeleteRemoveFavouriteResponse> removeFavorite(
    DeleteRemoveFavouriteRequest request,
  ) async {
    try {
      final result = await ApiClient.instance.delete(
        AppEndpoints.addFavoriteProvider(request.providerId),
      );
      return DeleteRemoveFavouriteResponse.fromJson(result.data);
    } catch (e) {
      rethrow;
    }
  }
}
