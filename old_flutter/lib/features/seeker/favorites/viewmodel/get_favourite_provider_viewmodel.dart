import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/get_favourite_provider/get_favourite_provider_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/get_favourite_provider/get_favourite_provider_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/viewmodel/get_favourite_provider_repository.dart';

final getFavouriteProviderViewModelProvider =
    AsyncNotifierProvider<
      GetFavouriteProviderViewModel,
      GetFavouriteProviderResponse?
    >(GetFavouriteProviderViewModel.new);

class GetFavouriteProviderViewModel
    extends AsyncNotifier<GetFavouriteProviderResponse?> {
  @override
  Future<GetFavouriteProviderResponse?> build() async {
    return null;
  }

  Future<void> getAllMyFavouriteProviders({
    required GetFavouriteProviderRequest request,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(getFavouriteProviderRepositoryProvider)
          .getAllFavouriteProvider(request: request),
    );
  }
}
