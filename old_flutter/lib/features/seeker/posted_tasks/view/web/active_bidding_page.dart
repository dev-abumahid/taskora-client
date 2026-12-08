import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/view/web/widget/seeker_service_detall.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/view/web/widget/seeker_service_filter.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/viewmodel/requested_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';

class ActiveBiddingPage extends ConsumerStatefulWidget {
  const ActiveBiddingPage({super.key});

  @override
  ConsumerState<ActiveBiddingPage> createState() => _ActiveBiddingPageState();
}

class _ActiveBiddingPageState extends ConsumerState<ActiveBiddingPage> {
  @override
  Widget build(BuildContext context) {
    final servicesAsyncValue = ref.watch(
      paginatedRequestedServicesProvider("bidding"),
    );

    return Padding(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.xl,
        children: [
          PageBar(title: "Active Bidding"),
          Expanded(child: _buildContent(ref, servicesAsyncValue)),
        ],
      ),
    );
  }

  Widget _buildContent(
    WidgetRef ref,
    AsyncValue<RequestedServicesPaginationState> servicesAsyncValue,
  ) {
    final paginatedNotifier = ref.read(
      paginatedRequestedServicesProvider("bidding").notifier,
    );

    return Column(
      spacing: AppDimens.lg,
      children: [
        SeekerServiceFilters(
          status: "bidding",
          onSearch:
              ({String? search, String? categoryId, String? locationText}) {
                paginatedNotifier.refresh(
                  search: search,
                  categoryId: categoryId,
                  locationText: locationText,
                );
              },
        ),
        Expanded(
          child: servicesAsyncValue.when(
            data: (paginationState) {
              final services = paginationState.items;
              if (services.isEmpty) {
                return const Center(child: Text("No active biddings found."));
              }

              return CustomPaginatedListView<ServiceItem>(
                items: services,
                hasMore: !paginationState.hasReachedMax,
                isLoadingMore: paginationState.isLoadingMore,
                onLoadMore: () => paginatedNotifier.fetchNextPage(),
                itemBuilder: (context, item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppDimens.md),
                    child: ServiceDetail(
                      serviceData: item,
                      isComingFromBidding: true,
                      onRefresh: () => paginatedNotifier.refresh(
                        search: paginationState.currentSearch,
                        categoryId: paginationState.currentCategoryId,
                        locationText: paginationState.currentLocationText,
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(
              child: Text('Error loading services: ${err.toString()}'),
            ),
          ),
        ),
      ],
    );
  }
}
