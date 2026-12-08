import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/time_ago.dart';
import 'package:service_marketplace_au_frontend/core/extensions/title_case.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/view/web/widget/provider_service_filter.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/get_feed/get_feed_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/get_feed/get_feed_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/viewmodel/feed_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class ProviderFeedPage extends ConsumerStatefulWidget {
  const ProviderFeedPage({super.key});

  @override
  ConsumerState<ProviderFeedPage> createState() => _ProviderFeedPageState();
}

class _ProviderFeedPageState extends ConsumerState<ProviderFeedPage> {
  late final TextEditingController _searchController;
  late final TextEditingController _locationController;
  String? _selectedCategory;
  int _selectedCategoryIndex = -1;

  // Replaced index tracking with initialized double continuous structures
  double? _minPrice;
  double? _maxPrice;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _locationController = TextEditingController();
    Future.microtask(_loadFeed);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _loadFeed() async {
    if (!mounted) return;
    await ref
        .read(feedViewModelProvider.notifier)
        .loadFeed(
          request: GetFeedRequest(
            search: _searchController.text.isEmpty
                ? null
                : _searchController.text,
            locationText: _locationController.text.isEmpty
                ? null
                : _locationController.text,
            categoryId: _selectedCategory,
            minPrice: _minPrice,
            maxPrice: _maxPrice,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final authAsync = ref.watch(authViewmodelProvider);
    final isAuthenticated = authAsync.value?.isAuthenticated ?? false;

    if (authAsync.hasValue && !isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(RouteNames.login);
      });
      return const SizedBox.shrink();
    }

    final feedAsync = ref.watch(feedViewModelProvider);
    final feedNotifier = ref.read(feedViewModelProvider.notifier);
    final isLoadingMore = ref.watch(feedLoadingMoreProvider);

    final items = feedAsync.value ?? <FeedItem>[];

    return Padding(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageBar(title: 'Service Feed'),
          const SizedBox(height: AppDimens.xl),
          ProviderServiceFilters(
            searchController: _searchController,
            locationController: _locationController,
            selectedCategoryIndex: _selectedCategoryIndex,

            currentPriceValues: RangeValues(
              _minPrice ?? AppConstants.minDefaultPrice,
              _maxPrice ?? AppConstants.maxDefaultPrice,
            ),

            onSearch: _loadFeed,
            onCategoryChanged: (value, index) {
              setState(() {
                _selectedCategory = value;
                _selectedCategoryIndex = index ?? -1;
              });
              _loadFeed();
            },
            onLocationChanged: (value) {
              // Note: If you have a local state variable for location,
              // remember to save it inside a setState() before running _loadFeed()
              _loadFeed();
            },
            onPriceRangeChanged: (min, max) {
              setState(() {
                _minPrice = min;
                _maxPrice = max;
              });
              // 2. Removed _loadFeed() here because onSearch: _loadFeed fires immediately after
            },
            onClearAll: () {
              setState(() {
                _selectedCategory = null;
                _selectedCategoryIndex = -1;
                _minPrice = null;
                _maxPrice = null;
              });
              // Hits the API exactly once after local variable adjustments
              _loadFeed();
            },
          ),
          const SizedBox(height: AppDimens.lg),
          Expanded(
            child: feedAsync.when(
              loading: () => items.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _buildPaginatedList(items, feedNotifier, isLoadingMore),
              error: (err, _) => items.isEmpty
                  ? Center(child: Text('Error: ${err.toString()}'))
                  : _buildPaginatedList(items, feedNotifier, isLoadingMore),
              data: (itemsData) {
                if (itemsData.isEmpty) {
                  return const Center(child: Text('No services available.'));
                }
                return _buildPaginatedList(
                  itemsData,
                  feedNotifier,
                  isLoadingMore,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginatedList(
    List<FeedItem> items,
    dynamic feedNotifier,
    bool isLoadingMore,
  ) {
    return CustomPaginatedListView<FeedItem>(
      items: items,
      hasMore: feedNotifier.hasMore,
      isLoadingMore: isLoadingMore,
      onLoadMore: () => feedNotifier.loadMore(),
      itemBuilder: (context, item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppDimens.md),
          child: _FeedCard(item: item, onRefresh: _loadFeed),
        );
      },
    );
  }
}

// ─── Feed Card ────────────────────────────────────────────────────────────────

class _FeedCard extends StatelessWidget {
  final FeedItem item;
  final VoidCallback onRefresh;
  const _FeedCard({required this.item, required this.onRefresh});

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
      if (diff.inHours < 24) return '${diff.inHours} hours ago';
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (_) {
      return iso;
    }
  }

  String _formatPrice(double price, String currency) {
    final prefix = currency == "AUD" ? "AU \$" : "$currency ";
    final formattedAmount = price % 1 == 0 ? price.toInt() : price;

    return '$prefix$formattedAmount';
  }

  Future<void> _navigateToDetails(BuildContext context) async {
    await context.push(
      RouteNames.providerFeedDetails.replaceAll(':feedId', item.id),
    );
    onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobile(context);

    return InkWell(
      onTap: isMobile ? () => _navigateToDetails(context) : null,
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(AppDimens.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          boxShadow: const [
            BoxShadow(
              color: Color(0x207E7E7E),
              offset: Offset(0, 0),
              blurRadius: AppDimens.sm,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppDimens.sm,
                children: [
                  if (item.categoryName.isNotEmpty)
                    _CategoryBadge(label: item.categoryName),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    item.descriptionString,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Row(
                    spacing: AppDimens.md,
                    children: [
                      if (item.locationString.isNotEmpty)
                        Row(
                          spacing: AppDimens.xs,
                          children: [
                            const ReusableSvgImage(
                              assetPath:
                                  'assets/icons/location_outline_icon.svg',
                              width: 14,
                              height: 14,
                              color: Color(0xFF717272),
                            ),
                            Text(
                              item.locationString,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF717272),
                              ),
                            ),
                          ],
                        ),
                      Row(
                        spacing: AppDimens.xs,
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 14,
                            color: Color(0xFF717272),
                          ),
                          Text(
                            item.createdAt.timeAgo,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF717272),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        spacing: AppDimens.xs,
                        children: [
                          const Icon(
                            Icons.calendar_month,
                            size: 14,
                            color: Color(0xFF717272),
                          ),
                          Text(
                            item.serviceDuration.toTitleCaseFromSnake,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF717272),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimens.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: AppDimens.md,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatPrice(item.budgetPrice, item.currency),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const Text(
                      'Budget',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (!isMobile)
                  PrimaryButton(
                    label: 'View Details',
                    width: 200,
                    height: 40,
                    onPressed: () => _navigateToDetails(context),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final String label;
  const _CategoryBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.sm,
        vertical: AppDimens.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.accent,
        ),
      ),
    );
  }
}
