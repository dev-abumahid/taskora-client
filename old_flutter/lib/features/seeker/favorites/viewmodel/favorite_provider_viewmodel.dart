import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/delete_remove_favourite/delete_remove_favourite_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/post_add_favourite/post_add_favourite_request.dart';

import '../repository/favorite_provider_repository.dart';

final favoritesProvider = AsyncNotifierProvider<FavoritesNotifier, bool>(
  () => FavoritesNotifier(),
);

class FavoritesNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    return false;
  }

  void setInitial(bool value) {
    state = AsyncValue.data(value);
  }

  Future<void> addFavorite(String id) async {
    state = AsyncValue.loading();

    try {
      final request = PostAddFavouriteRequest(providerId: id);
      await ref.read(favoriteProviderRepository).addFavorite(request);
      state = AsyncValue.data(true);
    } catch (e) {
      state = AsyncValue.data(false);
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> removeFavorite(String id) async {
    state = AsyncValue.loading();

    try {
      final request = DeleteRemoveFavouriteRequest(providerId: id);
      await ref.read(favoriteProviderRepository).removeFavorite(request);
      state = AsyncValue.data(true);
    } catch (e) {
      state = AsyncValue.data(false);
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }
}
