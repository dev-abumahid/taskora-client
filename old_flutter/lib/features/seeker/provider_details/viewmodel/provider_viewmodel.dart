import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/get_provider_detail/get_provider_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/get_provider_detail/get_provider_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/get_provider_reviews/provider_review.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/viewmodel/provider_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/post_book_provider/post_book_provider_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/post_book_provider/post_book_provider_response.dart';

/// ViewModel for provider-related actions
final providerViewModelProvider =
    AsyncNotifierProvider<ProviderViewModel, void>(ProviderViewModel.new);

/// Family provider for fetching provider detail by ID
final providerDetailProvider =
    FutureProvider.family<GetProviderDetailResponse?, String>((
      ref,
      providerId,
    ) async {
      // Directly call repository to avoid notifier initialization issues
      return ref
          .read(providerRepositoryProvider)
          .getProviderDetails(
            request: GetProviderDetailRequest(id: providerId),
          );
    });

/// Family provider for fetching reviews by providerId + page
class ProviderReviewsParams {
  final String providerId;
  final int page;
  const ProviderReviewsParams({required this.providerId, required this.page});

  @override
  bool operator ==(Object other) =>
      other is ProviderReviewsParams &&
      other.providerId == providerId &&
      other.page == page;

  @override
  int get hashCode => Object.hash(providerId, page);
}

final providerReviewsProvider =
    FutureProvider.family<List<ProviderReview>, ProviderReviewsParams>((
      ref,
      params,
    ) async {
      return ref
          .read(providerRepositoryProvider)
          .getProviderReviews(providerId: params.providerId, page: params.page);
    });

class ProviderViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// Fetch provider details by ID
  Future<GetProviderDetailResponse?> getProviderDetail({
    required String providerId,
  }) async {
    try {
      return await ref
          .read(providerRepositoryProvider)
          .getProviderDetails(
            request: GetProviderDetailRequest(id: providerId),
          );
    } catch (e) {
      rethrow;
    }
  }

  /// Submit booking request for a provider
  Future<PostBookProviderResponse> submitBookProviderForm({
    required PostBookProviderRequest request,
  }) async {
    state = const AsyncLoading();
    try {
      final response = await ref
          .read(providerRepositoryProvider)
          .bookProvider(request: request);
      state = const AsyncData(null);
      return response;
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }
}
