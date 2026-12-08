import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/view/web/widget/seeker_service_detall.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/view/web/widget/seeker_service_filter.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/viewmodel/requested_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class ServiceListViewPage extends ConsumerStatefulWidget {
  final String status;
  const ServiceListViewPage({super.key, required this.status});

  @override
  ConsumerState<ServiceListViewPage> createState() =>
      _ServiceListViewPageState();
}

class _ServiceListViewPageState extends ConsumerState<ServiceListViewPage> {
  @override
  Widget build(BuildContext context) {
    // Watch the paginated provider for the current status
    final servicesAsyncValue = ref.watch(
      paginatedRequestedServicesProvider(widget.status),
    );

    // Get the notifier for actions like refreshing
    final paginatedNotifier = ref.read(
      paginatedRequestedServicesProvider(widget.status).notifier,
    );

    return Column(
      spacing: AppDimens.lg,
      children: [
        SeekerServiceFilters(
          status: widget.status,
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
                return const Center(child: Text("No services found."));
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
                      isComingFromBidding: false,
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
            error: (error, stack) =>
                Center(child: Text('Error: ${error.toString()}')),
          ),
        ),
      ],
    );
  }
}
