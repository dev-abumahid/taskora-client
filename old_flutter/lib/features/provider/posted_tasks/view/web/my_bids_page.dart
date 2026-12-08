import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_bids/get_my_bids_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/view/web/widget/provider_service_filter.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/viewmodel/my_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/service_info.dart';

class MyBidsPage extends StatelessWidget {
  const MyBidsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.xl,
        children: [
          const PageBar(title: "My Bids"),
          const Expanded(child: _MyBidsTabbedContent()),
        ],
      ),
    );
  }
}

class _MyBidsTabbedContent extends ConsumerWidget {
  const _MyBidsTabbedContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bidCountsAsync = ref
        .watch(myServicesViewModelProvider.notifier)
        .getBidCounts();
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEBF0FA),
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: AppDimens.xs,
              ),
              indicatorColor: AppColors.primary,
              indicatorSize: TabBarIndicatorSize.tab,
              labelStyle: const TextStyle(
                fontSize: AppDimens.fontLg,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0E0E0E),
              ),
              unselectedLabelStyle: const TextStyle(
                color: Color(0xFF0E0E0E),
                fontSize: AppDimens.fontLg,
                fontWeight: FontWeight.w500,
              ),
              tabs: [
                FutureBuilder(
                  future: bidCountsAsync,
                  builder: (context, snapshot) {
                    final counts = snapshot.data?.data;
                    return _TabWithNumber(
                      title: 'Bidding',
                      number: counts?.bidding ?? 0,
                    );
                  },
                ),
                FutureBuilder(
                  future: bidCountsAsync,
                  builder: (context, snapshot) => _TabWithNumber(
                    title: 'Accepted',
                    number: snapshot.data?.data.accepted ?? 0,
                  ),
                ),
                FutureBuilder(
                  future: bidCountsAsync,
                  builder: (context, snapshot) => _TabWithNumber(
                    title: 'Declined',
                    number: snapshot.data?.data.declined ?? 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.lg),
          const Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              children: [
                _BidsStatusView(bidStatus: "bidding"),
                _BidsStatusView(bidStatus: "accepted"),
                _BidsStatusView(bidStatus: "declined"),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabWithNumber extends StatelessWidget {
  final String title;
  final int number;

  const _TabWithNumber({required this.title, required this.number});

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppDimens.md,
        children: [
          Text(title),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.md,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppDimens.radiusXl * 2),
            ),
            child: Text(
              number.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: AppDimens.fontMd,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BidsStatusView extends ConsumerStatefulWidget {
  final String? bidStatus;
  const _BidsStatusView({this.bidStatus});

  @override
  ConsumerState<_BidsStatusView> createState() => _BidsStatusViewState();
}

class _BidsStatusViewState extends ConsumerState<_BidsStatusView> {
  late final TextEditingController _searchController;
  late final TextEditingController _locationController;
  String? _selectedCategory;
  int _selectedCategoryIndex = -1;

  // Updated from index variables to hold float/double numerical range states
  double? _minRange;
  double? _maxRange;
  String? _selectedLocation;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController()
      ..addListener(() {
        _fetchBids();
      });
    _locationController = TextEditingController()
      ..addListener(() {
        if (_locationController.text.isEmpty && _selectedLocation != null) {
          _selectedLocation = null;
          _fetchBids();
        }
      });
  }

  @override
  void dispose() {
    _locationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _fetchBids() {
    ref
        .read(paginatedMyBidsProvider((bidStatus: widget.bidStatus)).notifier)
        .refresh(
          search: _searchController.text.isEmpty
              ? null
              : _searchController.text,
          categoryId: _selectedCategory,
          locationText: _selectedLocation,
          minPrice: _minRange,
          maxPrice: _maxRange,
        );
  }

  @override
  Widget build(BuildContext context) {
    final bidsAsyncValue = ref.watch(
      paginatedMyBidsProvider((bidStatus: widget.bidStatus)),
    );

    return Column(
      spacing: AppDimens.lg,
      children: [
        ProviderServiceFilters(
          searchController: _searchController,
          locationController: _locationController,
          selectedCategoryIndex: _selectedCategoryIndex,

          currentPriceValues: RangeValues(
            _minRange ?? AppConstants.minDefaultPrice,
            _maxRange ?? AppConstants.maxDefaultPrice,
          ),

          onPriceRangeChanged: (min, max) {
            setState(() {
              _minRange = min;
              _maxRange = max;
            });
          },
          onCategoryChanged: (v, index) {
            setState(() {
              _selectedCategory = v;
              _selectedCategoryIndex = index ?? -1;
            });
            _fetchBids();
          },
          onSearch: _fetchBids,
          onLocationChanged: (v) {
            setState(() => _selectedLocation = v);
            _fetchBids();
          },
          onClearAll: () {
            // Clear out all parent filter tracking records at the exact same time
            setState(() {
              _selectedCategory = null;
              _selectedCategoryIndex = -1;
              _minRange = null;
              _maxRange = null;
              _selectedLocation = null;
            });
            // Fire exactly ONE API endpoint dispatch call
            _fetchBids();
          },
        ),
        Expanded(
          child: bidsAsyncValue.when(
            data: (paginationState) {
              final bids = paginationState.items;
              if (bids.isEmpty) {
                return Center(
                  child: Text("No ${widget.bidStatus ?? 'active'} bids found."),
                );
              }
              return CustomPaginatedListView<BidItem>(
                items: bids,
                hasMore: !paginationState.hasReachedMax,
                isLoadingMore: paginationState.isLoadingMore,
                onLoadMore: () => ref
                    .read(
                      paginatedMyBidsProvider((
                        bidStatus: widget.bidStatus,
                      )).notifier,
                    )
                    .fetchNextPage(),
                itemBuilder: (context, item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppDimens.md),
                    child: widget.bidStatus == "bidding"
                        ? _BiddingDetail(bidItem: item)
                        : _BiddingShortDetail(bidItem: item),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) =>
                Center(child: Text('Error loading bids: $err')),
          ),
        ),
      ],
    );
  }
}

class _BiddingDetail extends StatelessWidget {
  final BidItem bidItem;
  const _BiddingDetail({required this.bidItem});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        boxShadow: const [
          BoxShadow(
            color: Color(0x407E7E7E),
            offset: Offset(0, 0),
            blurRadius: AppDimens.sm,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.lg,
        children: [
          buildMobileServiceClickable(
            context: context,
            onTap: () {
              context.push(
                RouteNames.providerFeedDetails.replaceFirst(
                  ':feedId',
                  bidItem.job.id,
                ),
              );
            },
            child: ServiceListItemInfo(
              status: bidItem.status,
              title: bidItem.job.title,
              createdAt: bidItem.createdAt,
              locationText: bidItem.job.locationText ?? "N/A",
              budgetPrice: bidItem.job.budgetPrice ?? 0.0,
              categoryName: bidItem.job.category?.name ?? "N/A",
              description: bidItem.job.description ?? "N/A",
              currency: "AUD",
            ),
          ),
          if (!LayoutUtils.isMobile(context)) ...[
            const Divider(),
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 150,
                child: PrimaryButton(
                  label: "View Detail",
                  isOutlined: true,
                  borderSide: BorderSide(
                    color: AppColors.textPrimary,
                    width: 1,
                  ),
                  textColor: AppColors.textPrimary,
                  onPressed: () {
                    context.push(
                      RouteNames.providerFeedDetails.replaceFirst(
                        ':feedId',
                        bidItem.job.id,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BiddingShortDetail extends StatelessWidget {
  final BidItem bidItem;
  const _BiddingShortDetail({required this.bidItem});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        boxShadow: const [
          BoxShadow(
            color: Color(0x407E7E7E),
            offset: Offset(0, 0),
            blurRadius: AppDimens.sm,
            spreadRadius: 0,
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Flex(
          direction: (LayoutUtils.isMobile(context))
              ? Axis.vertical
              : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimens.md,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppDimens.md,
                children: [
                  Row(
                    spacing: AppDimens.md,
                    children: [
                      Flexible(
                        child: Text(
                          bidItem.job.title,
                          style: const TextStyle(
                            fontSize: AppDimens.fontXl2,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.md,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: bidItem.status == 'accepted'
                              ? const Color.fromRGBO(223, 241, 233, 1)
                              : const Color.fromRGBO(255, 243, 243, 1),
                          border: Border.all(
                            color: bidItem.status == 'accepted'
                                ? const Color.fromRGBO(41, 163, 106, 1)
                                : const Color.fromRGBO(217, 53, 51, 1),
                          ),
                        ),
                        child: Text(
                          bidItem.status == 'accepted'
                              ? "Accepted"
                              : "Declined",
                          style: TextStyle(
                            color: bidItem.status == 'accepted'
                                ? const Color.fromRGBO(41, 163, 106, 1)
                                : const Color.fromRGBO(217, 53, 51, 1),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  IntrinsicHeight(
                    child: Row(
                      spacing: AppDimens.md,
                      children: [
                        Row(
                          spacing: AppDimens.sm,
                          children: [
                            const ReusableSvgImage(
                              assetPath:
                                  "assets/icons/location_outline_icon.svg",
                              width: AppDimens.iconMd,
                              height: AppDimens.iconMd,
                              color: Color(0xFF717272),
                            ),
                            Text(
                              bidItem.job.locationText ?? "N/A",
                              style: const TextStyle(
                                fontSize: AppDimens.fontMd,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF717272),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          spacing: AppDimens.sm,
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: Color(0xFF717272),
                            ),
                            Text(
                              (bidItem.updatedAt ?? bidItem.createdAt) != null
                                  ? "${DateTime.now().difference(DateTime.parse(bidItem.updatedAt ?? bidItem.createdAt!)).inHours} hours ago"
                                  : "N/A",
                              style: const TextStyle(
                                fontSize: AppDimens.fontMd,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF717272),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flex(
                  direction: (LayoutUtils.isMobile(context))
                      ? Axis.vertical
                      : Axis.horizontal,
                  spacing: AppDimens.md,
                  crossAxisAlignment: (LayoutUtils.isMobile(context))
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,

                  children: [
                    Text.rich(
                      TextSpan(
                        text: "Posted by ",
                        style: TextStyle(color: AppColors.textSecondary),
                        children: [
                          TextSpan(
                            text: bidItem.seekerName ?? "N/A",
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: (LayoutUtils.isMobile(context))
                          ? double.infinity
                          : 150,
                      child: PrimaryButton(
                        label: "View Detail",
                        isOutlined: true,
                        borderSide: BorderSide(
                          color: AppColors.textPrimary,
                          width: 1,
                        ),
                        textColor: AppColors.textPrimary,

                        onPressed: () {
                          context.push(
                            RouteNames.providerFeedDetails.replaceFirst(
                              ':feedId',
                              bidItem.job.id,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Widget buildMobileServiceClickable({
  required BuildContext context,
  required Widget child,
  required VoidCallback? onTap,
}) {
  return (LayoutUtils.isMobile(context))
      ? InkWell(onTap: onTap, child: child)
      : child;
}
