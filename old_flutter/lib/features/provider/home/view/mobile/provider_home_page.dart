import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/core/extensions/time_ago.dart';
import 'package:service_marketplace_au_frontend/core/extensions/title_case.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/view/mobile/widget/provider_incomplete_profile_card.dart';
import 'package:service_marketplace_au_frontend/shared/providers/nav_profile_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/get_feed/get_feed_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/viewmodel/feed_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/primary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/search_and_filter.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

import '../../../../../core/services/fcm_service.dart';
import '../../../../../core/services/storage_service.dart';
import '../../../../../shared/constants/app_platform.dart';
import '../../../../common/fcm/fcm_token_repo.dart';

/// ProviderHomePage refactored to use Slivers for better performance and UI behavior.
/// Horizontal spacing is handled via internal padding and margins to avoid using SliverPadding around the list.
/// Implements pagination by listening to scroll events.
class ProviderHomePage extends ConsumerStatefulWidget {
  const ProviderHomePage({super.key});

  @override
  ConsumerState<ProviderHomePage> createState() => _ProviderHomePageState();
}

class _ProviderHomePageState extends ConsumerState<ProviderHomePage> {
  late TextEditingController _searchController;
  late ScrollController _scrollController;

  Future<void> _loadFeed({Filter? filter}) async {
    if (!mounted) return;

    await ref
        .read(feedViewModelProvider.notifier)
        .loadFeed(
          request: GetFeedRequest(
            search: _searchController.text.isEmpty
                ? null
                : _searchController.text,
            locationText: filter?.location,
            categoryId: filter?.category?.value,
            minPrice: filter?.minPrice,
            maxPrice: filter?.maxPrice,
          ),
        );
  }

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();
    _scrollController = ScrollController()..addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadFeed();

      await _updateFcmToken();
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(navProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PrimaryAppBar(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _loadFeed(),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // 1. Welcome Section: Internal padding used instead of SliverPadding.
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.screenHPadding,
                    AppDimens.md,
                    AppDimens.screenHPadding,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, ${profileAsync.value?.firstName ?? "Provider"}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppDimens.fontMd,
                        ),
                      ),
                      const SizedBox(height: AppDimens.xxs),
                      const Text(
                        'What service do you want?',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: AppDimens.fontXl2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppDimens.sm),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: ProviderCompleteCardIncompleteProfile(
                  onTap: () async {
                    await context.push(RouteNames.providerSettings);
                    if (mounted) {
                      ref
                          .read(providerCompletenessViewModelProvider.notifier)
                          .refresh();
                    }
                  },
                ),
              ),

              // 2. Search & Filter: Pinned Header with internal padding and opaque background.
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverPinnedHeaderDelegate(
                  height: 72.0,
                  child: Container(
                    color: AppColors.background,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.screenHPadding,
                    ),
                    alignment: Alignment.center,
                    child: SearchAndFilter(
                      controller: _searchController,
                      onSearchChanged: (value) {
                        _searchController.text = value;
                        _loadFeed();
                      },
                      onClearFilter: () {
                        _searchController.text = "";
                        _loadFeed();
                      },

                      onSearchSubmitted: (value) => _loadFeed(),
                      onApplyFilter: (value) => _loadFeed(filter: value),
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppDimens.md)),

              // 3. Job List: Horizontal padding handled via horizontal margin in _JobCard.
              const _SliverJobList(),

              // Bottom Spacing
              const SliverToBoxAdapter(child: SizedBox(height: AppDimens.xl)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateFcmToken() async {
    try {
      final token = await FcmService().getFcmToken();
      final savedToken = await StorageService.getFcmToken();

      if (token == null || token == savedToken) return;

      final platform = kIsWeb
          ? AppPlatform.web
          : Platform.isAndroid
          ? AppPlatform.android
          : AppPlatform.ios;

      final fcmRepo = ref.read(fcmRepoProvider);

      await fcmRepo.register(token, platform);
      await StorageService.saveFcmToken(token);
    } catch (e, st) {
      log('$runtimeType: Error updating FCM token', error: e, stackTrace: st);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(feedViewModelProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();

    super.dispose();
  }
}

/// A Sliver-based job list that handles loading, error, and data states.
class _SliverJobList extends ConsumerWidget {
  const _SliverJobList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(feedViewModelProvider);
    final isLoadingMore = ref.watch(feedLoadingMoreProvider);

    return feedAsync.when(
      loading: () => const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Text('Error: ${err.toString()}')),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                'No jobs available at the moment.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          );
        }

        return SliverList.separated(
          itemCount: items.length + (isLoadingMore ? 1 : 0),
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppDimens.md),
          itemBuilder: (context, index) {
            if (index < items.length) {
              final item = items[index];

              return _JobCard(
                jobId: item.id,
                title: item.title,
                location: item.locationText,
                category: item.categoryName,
                price: item.budgetPrice,
                createdAt: item.createdAt.timeAgo,
                serviceDuration: item.serviceDuration.toTitleCaseFromSnake,
              );
            } else {
              return PaginationLoading();
            }
          },
        );
      },
    );
  }
}

class _JobCard extends StatelessWidget {
  final String jobId;
  final String title;
  final String location;
  final String category;
  final double price;
  final String createdAt;
  final String serviceDuration;

  const _JobCard({
    required this.jobId,
    required this.title,
    required this.location,
    required this.category,
    required this.price,
    required this.createdAt,
    required this.serviceDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Margin provides the horizontal spacing previously handled by SliverPadding
      margin: const EdgeInsets.symmetric(horizontal: AppDimens.screenHPadding),
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.sm,
                    vertical: AppDimens.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF9C3),
                    borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                  ),
                  child: Text(
                    category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: AppDimens.fontXs,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF854D0E),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              Text(
                createdAt,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppDimens.fontSm,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: AppDimens.fontLg,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimens.smMd),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: AppDimens.iconSm,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppDimens.xs),
              Expanded(
                child: Text(
                  location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppDimens.fontSmMd,
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              Container(width: 1, height: 12, color: AppColors.divider),
              const SizedBox(width: AppDimens.sm),
              Flexible(
                child: Text(
                  serviceDuration,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppDimens.fontSmMd,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.md),
          Text(
            currencyFormat("AUD", price),
            style: const TextStyle(
              fontSize: AppDimens.fontXl,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppDimens.md),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: PrimaryButton(
              label: 'View Details',
              onPressed: () =>
                  context.go('${RouteNames.providerHome}/job-details/$jobId'),
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            ),
          ),
        ],
      ),
    );
  }
}

/// A reusable delegate for a pinned sliver header.
class _SliverPinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _SliverPinnedHeaderDelegate({required this.child, required this.height});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(color: Colors.transparent, child: child);
  }

  @override
  bool shouldRebuild(covariant _SliverPinnedHeaderDelegate oldDelegate) {
    return oldDelegate.child != child || oldDelegate.height != height;
  }
}
