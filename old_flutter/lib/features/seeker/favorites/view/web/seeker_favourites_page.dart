import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/get_favourite_provider/get_favourite_provider_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/model/get_favourite_provider/get_favourite_provider_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/viewmodel/get_favourite_provider_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/view/web/widget/seeker_service_filter.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/provider_card.dart';

class SeekerFavoritesPage extends ConsumerStatefulWidget {
  const SeekerFavoritesPage({super.key});

  @override
  ConsumerState<SeekerFavoritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends ConsumerState<SeekerFavoritesPage> {
  // Keep track of active search parameters inside the page state
  String? _searchQuery;
  String? _selectedCategory;
  String? _locationQuery;

  @override
  void initState() {
    super.initState();
    // Fetch initial list on load (no filters)
    Future.microtask(() => _fetchFavourites());
  }

  void _fetchFavourites() {
    final request = GetFavouriteProviderRequest(
      search: _searchQuery,
      categoryID: _selectedCategory,
      state: _locationQuery,
    );
    ref
        .read(getFavouriteProviderViewModelProvider.notifier)
        .getAllMyFavouriteProviders(request: request);
  }

  @override
  Widget build(BuildContext context) {
    final favouritesAsync = ref.watch(getFavouriteProviderViewModelProvider);

    return Padding(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.lg,
        children: [
          PageBar(title: "Favourites"),
          Expanded(child: _buildContent(favouritesAsync)),
        ],
      ),
    );
  }

  Widget _buildContent(
    AsyncValue<GetFavouriteProviderResponse?> favouritesAsync,
  ) {
    return Column(
      spacing: AppDimens.lg,
      children: [
        SeekerServiceFilters(
          status: "favourite",
          onSearch: ({search, categoryId, locationText}) {
            setState(() {
              _searchQuery = search;
              _selectedCategory = categoryId;
              _locationQuery = locationText;
            });
            _fetchFavourites();
          },
        ),
        Expanded(
          child: favouritesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Center(child: Text("No favorites found.")),
            data: (response) {
              final providers = response?.data.items ?? [];

              if (providers.isEmpty) {
                return const Center(child: Text("No favorites found."));
              }
              final isMobile = LayoutUtils.isMobile(context);
              return GridView.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: isMobile ? double.infinity : 380,
                  mainAxisSpacing: AppDimens.md,
                  crossAxisSpacing: AppDimens.md,
                  mainAxisExtent: 420,
                ),
                itemCount: providers.length,
                itemBuilder: (context, index) {
                  final p = providers[index];
                  return ProviderCard(
                    providerId: p.id,
                    name: p.name,
                    trade: p.categories.isNotEmpty
                        ? p.categories.first
                        : 'Provider',
                    rating: p.avgRating ?? 0,
                    location: p.state,
                    rate:
                        (p.ratePerHourWeekday == null ||
                            p.ratePerHourWeekday == 0)
                        ? "N/A"
                        : '\$${p.ratePerHourWeekday!.toStringAsFixed(0)} / hr',
                    jobSuccess: p.jobSuccessRate?.round() ?? 0,
                    isBookmarked: p.isFavourite,
                    avatarUrl: p.avatarUrl.isNotEmpty ? p.avatarUrl : null,
                    onViewProfile: () {
                      final path = RouteNames.providerFavouritesProfile
                          .replaceAll(':providerId', p.id);
                      context.go(path);
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
