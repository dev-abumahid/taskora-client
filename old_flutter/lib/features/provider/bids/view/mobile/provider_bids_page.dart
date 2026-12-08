import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/time_ago.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_bids/get_my_bids_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/viewmodel/my_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/primary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/search_and_filter.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class ProviderBidsPage extends ConsumerStatefulWidget {
  const ProviderBidsPage({super.key});

  @override
  ConsumerState<ProviderBidsPage> createState() => _ProviderBidsPageState();
}

class _ProviderBidsPageState extends ConsumerState<ProviderBidsPage> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;

  Future<void> _fetchBids({Filter? filter}) async {
    if (!mounted) return;
    final request = GetMyBidsRequest(
      search: _searchController.text.isEmpty ? null : _searchController.text,
      categoryId: filter?.category?.value,
      locationText: filter?.location,
      minPrice: filter?.minPrice,
      maxPrice: filter?.maxPrice,
    );
    await ref.read(bidsViewModelProvider.notifier).loadBids(request: request);
  }

  void _onScroll() {
    // Detect if user is near the bottom to trigger pagination
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(bidsViewModelProvider.notifier).loadMore();
    }
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController()..addListener(_onScroll);
    Future.microtask(() => _fetchBids());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bidsAsync = ref.watch(bidsViewModelProvider);
    final isLoadingMore = ref.watch(bidsLoadingMoreProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PrimaryAppBar(),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.screenHPadding,
          ),
          child: Column(
            children: [
              const SizedBox(height: AppDimens.md),
              SearchAndFilter(
                controller: _searchController,
                onSearchChanged: (value) {
                  _searchController.text = value;
                  _fetchBids();
                },
                onSearchSubmitted: (value) => _fetchBids(),
                onApplyFilter: (value) => _fetchBids(filter: value),
                onClearFilter: () {
                  _searchController.text = "";
                  _fetchBids();
                },
              ),
              const SizedBox(height: AppDimens.md),
              Expanded(
                child: bidsAsync.when(
                  data: (bids) {
                    if (bids.isEmpty) {
                      return const Center(child: Text("No bids found."));
                    }
                    return RefreshIndicator(
                      onRefresh: () => _fetchBids(),
                      child: ListView.separated(
                        controller: _scrollController,
                        // If loading more, add an extra item for the progress indicator
                        itemCount: bids.length + (isLoadingMore ? 1 : 0),
                        separatorBuilder: (context, index) {
                          // Don't show separator after the last bid if loader is next
                          if (index < bids.length - 1) {
                            return const SizedBox(height: AppDimens.md);
                          }
                          return const SizedBox.shrink();
                        },
                        itemBuilder: (context, index) {
                          if (index < bids.length) {
                            final bid = bids[index];
                            return _BidCard(
                              jobId: bid.job.id,
                              status: bid.status,
                              title: bid.job.title,
                              location: bid.job.locationText ?? "N/A",
                              category: bid.job.category?.name ?? "N/A",
                              price: bid.job.budgetPrice ?? 0,
                              createdAt: bid.createdAt.timeAgo,
                            );
                          } else {
                            // Bottom loader for pagination
                            return PaginationLoading();
                          }
                        },
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, stack) =>
                      Center(child: Text('Error loading bids: $err')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BidCard extends StatelessWidget {
  final String jobId;
  final String title;
  final String location;
  final String category;
  final double price;
  final String createdAt;
  final String status;

  const _BidCard({
    required this.jobId,
    required this.title,
    required this.location,
    required this.category,
    required this.price,
    required this.createdAt,
    this.status = 'Bidding',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Tag
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.smMd,
                  vertical: AppDimens.xxs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                  border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    fontSize: AppDimens.fontXs,
                    fontWeight: FontWeight.w500,
                    color: AppColors.accent,
                  ),
                ),
              ),
              Text(
                createdAt,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppDimens.fontSm,
                ),
              ),
              // const SizedBox(width: AppDimens.xs),
              // const Icon(
              //   Icons.more_vert,
              //   size: AppDimens.iconMd,
              //   color: AppColors.textPrimary,
              // ),
            ],
          ),
          const SizedBox(height: AppDimens.sm),

          // Title, Timestamp, and Menu Icon Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppDimens.fontLg,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.smMd),

          // Info Row: Location | Price | Category
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: AppDimens.iconSm,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppDimens.xs),
              Flexible(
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
              _buildVerticalDivider(),
              Text(
                currencyFormat("AUD", price),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppDimens.fontSmMd,
                  fontWeight: FontWeight.w500,
                ),
              ),
              _buildVerticalDivider(),
              Flexible(
                child: Text(
                  category,
                  style: const TextStyle(
                    color: Color(0xFFEAB308),
                    fontSize: AppDimens.fontSmMd,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.lg),

          // View Details Button
          SizedBox(
            width: double.infinity,
            height: 44,
            child: PrimaryButton(
              label: 'View Details',
              onPressed: () =>
                  context.go('${RouteNames.providerBids}/bid-details/$jobId'),
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.smMd),
      child: Container(width: 1, height: 14, color: AppColors.divider),
    );
  }
}
