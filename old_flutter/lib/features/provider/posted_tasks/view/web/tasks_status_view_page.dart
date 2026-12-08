import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_services/get_my_services_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/patch_job_status/patch_job_status_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/view/web/widget/provider_service_filter.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/viewmodel/my_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/service_info.dart';

class TasksStatusViewPage extends ConsumerStatefulWidget {
  final String status;
  const TasksStatusViewPage({super.key, required this.status});

  @override
  ConsumerState<TasksStatusViewPage> createState() =>
      _TasksStatusViewPageState();
}

class _TasksStatusViewPageState extends ConsumerState<TasksStatusViewPage> {
  late final TextEditingController _searchController;
  late final TextEditingController _locationController;
  String? _selectedCategory;
  int _selectedCategoryIndex = -1;

  // Replaced the fixed index parameter with real decimal double tracks
  double? _minPrice;
  double? _maxPrice;
  String? _selectedLocation;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _locationController = TextEditingController()
      ..addListener(() {
        if (_locationController.text.isEmpty && _selectedLocation != null) {
          _selectedLocation = null;
          _fetchServices();
        }
      });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _fetchServices() {
    ref
        .read(paginatedMyServicesProvider(widget.status).notifier)
        .refresh(
          search: _searchController.text.isEmpty
              ? null
              : _searchController.text,
          categoryId: _selectedCategory,
          locationText: _selectedLocation,
          minPrice: _minPrice,
          maxPrice: _maxPrice,
        );
  }

  @override
  Widget build(BuildContext context) {
    final servicesAsyncValue = ref.watch(
      paginatedMyServicesProvider(widget.status),
    );

    return Column(
      spacing: AppDimens.lg,
      children: [
        ProviderServiceFilters(
          searchController: _searchController,
          locationController: _locationController,
          selectedCategoryIndex: _selectedCategoryIndex,

          currentPriceValues: RangeValues(
            _minPrice ?? AppConstants.minDefaultPrice,
            _maxPrice ?? AppConstants.minDefaultPrice,
          ),

          onCategoryChanged: (value, index) {
            setState(() {
              _selectedCategory = value;
              _selectedCategoryIndex = index ?? -1;
            });
            _fetchServices();
          },
          onLocationChanged: (value) {
            setState(() => _selectedLocation = value);
            _fetchServices();
          },
          onPriceRangeChanged: (min, max) {
            setState(() {
              _minPrice = min;
              _maxPrice = max;
            });
            // Removed _fetchServices() here because the widget triggers onSearch right after this!
          },
          onSearch: _fetchServices,
          onClearAll: () {
            setState(() {
              _selectedCategory = null;
              _selectedCategoryIndex = -1;
              _minPrice = null;
              _maxPrice = null;
              _selectedLocation = null;
            });
            _fetchServices();
          },
        ),
        Expanded(
          child: servicesAsyncValue.when(
            data: (paginationState) {
              final services = paginationState.items;
              if (services.isEmpty) {
                return Center(
                  child: Text(
                    "No ${widget.status.replaceAll('_', ' ')} services found.",
                  ),
                );
              }
              return CustomPaginatedListView<ServiceItem>(
                items: services,
                hasMore: !paginationState.hasReachedMax,
                isLoadingMore: paginationState.isLoadingMore,
                onLoadMore: () => ref
                    .read(paginatedMyServicesProvider(widget.status).notifier)
                    .fetchNextPage(),
                itemBuilder: (context, item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppDimens.md),
                    child: _ServiceDetail(
                      serviceData: item,
                      status: widget.status,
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

class _ServiceDetail extends ConsumerWidget {
  final ServiceItem serviceData;
  final String status;

  const _ServiceDetail({required this.serviceData, required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        boxShadow: [
          BoxShadow(
            color: const Color(0x407E7E7E),
            offset: const Offset(0, 0),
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
                  serviceData.id,
                ),
              );
            },
            child: ServiceListItemInfo(
              status: serviceData.status,
              title: serviceData.title,
              createdAt: serviceData.createdAt,
              locationText: serviceData.locationText,
              budgetPrice: serviceData.price,
              categoryName: serviceData.categoryName ?? "N/A",
              description: serviceData.description,
              currency: "AUD",
            ),
          ),

          if (serviceData.status.toLowerCase() == 'to_do' ||
              (serviceData.status.toLowerCase() == 'in_progress'))
            const Divider(),
          Flex(
            direction: (LayoutUtils.isMobile(context))
                ? Axis.vertical
                : Axis.horizontal,
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppDimens.md,
            children: [
              if (serviceData.status.toLowerCase() == 'to_do')
                PrimaryButton(
                  width: (LayoutUtils.isMobile(context))
                      ? double.infinity
                      : 200,
                  label: "Mark as In Progress",
                  onPressed: () async {
                    try {
                      await ref
                          .read(myServicesViewModelProvider.notifier)
                          .patchJobStatus(
                            request: PatchJobStatusRequest(
                              jobId: serviceData.id,
                              status: 'in_progress',
                            ),
                          );
                      ref.invalidate(myServiceCountsProvider);
                      ref
                          .read(paginatedMyServicesProvider(status).notifier)
                          .refresh();
                    } on DioException catch (e) {
                      String message =
                          e.response?.data['message'] ?? "Something went wrong";
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    }
                  },
                ),
              if (serviceData.status.toLowerCase() == 'in_progress')
                PrimaryButton(
                  width: (LayoutUtils.isMobile(context))
                      ? double.infinity
                      : 180,
                  label: "Mark as Completed",
                  onPressed: () async {
                    try {
                      await ref
                          .read(myServicesViewModelProvider.notifier)
                          .patchJobStatus(
                            request: PatchJobStatusRequest(
                              jobId: serviceData.id,
                              status: 'completed',
                            ),
                          );
                      ref.invalidate(myServiceCountsProvider);
                      ref
                          .read(paginatedMyServicesProvider(status).notifier)
                          .refresh();
                    } on DioException catch (e) {
                      String message =
                          e.response?.data['message'] ?? "Something went wrong";
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    }
                  },
                ),
              if (!LayoutUtils.isMobile(context))
                PrimaryButton(
                  width: 150,
                  label: "View Detail",
                  isOutlined: true,
                  borderSide: BorderSide(color: AppColors.cardBorder, width: 1),
                  textColor: AppColors.textPrimary,

                  onPressed: () {
                    context.push(
                      RouteNames.providerFeedDetails.replaceFirst(
                        ':feedId',
                        serviceData.id,
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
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
