import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/time_ago.dart';
import 'package:service_marketplace_au_frontend/core/helpers/datetime_formatters.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/get_my_services/get_my_services_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/model/patch_job_status/patch_job_status_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/viewmodel/my_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/primary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/tab_bars/custom_tab_view.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/task_brief_info.dart';

class ProviderServicesPage extends ConsumerWidget {
  const ProviderServicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: PrimaryAppBar(),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: CustomTabView(
            tabs: const ['To Do', 'In Progress', 'Completed', 'Cancelled'],
            tabColors: const [
              Color(0xFF9D174D),
              Color(0xFF4D7C0F),
              Color(0xFF166534),
              Color(0xFFDC2626),
            ],
            pages: [
              const _ServiceList('to_do'),
              const _ServiceList('in_progress'),
              const _ServiceList('completed'),
              const _ServiceList('cancelled'),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceList extends ConsumerStatefulWidget {
  final String status;
  const _ServiceList(this.status);

  @override
  ConsumerState<_ServiceList> createState() => _ServiceListState();
}

class _ServiceListState extends ConsumerState<_ServiceList> {
  late final ScrollController _scrollController;

  Future<void> _fetchServices() async {
    if (!mounted) return;
    await ref
        .read(servicesViewModelProvider.notifier)
        .loadServices(request: GetMyServicesRequest(status: widget.status));
  }

  Future<void> _updateServiceStatus(
    String serviceId,
    String updateStatus,
  ) async {
    try {
      await ref
          .read(myServicesViewModelProvider.notifier)
          .patchJobStatus(
            request: PatchJobStatusRequest(
              jobId: serviceId,
              status: updateStatus,
            ),
          );
      // Refresh the current list after status update
      await _fetchServices();
    } on DioException catch (e) {
      if (!mounted) return;
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _navigateToDetails(String serviceId) {
    context.go(
      "${RouteNames.providerMyServices}${RouteNames.providerServiceDetails.replaceAll(":serviceId", serviceId)}",
    );
  }

  void _serviceAction(String serviceId) {
    switch (widget.status) {
      case 'to_do':
        _updateServiceStatus(serviceId, 'in_progress');
        break;
      case 'in_progress':
        _updateServiceStatus(serviceId, 'completed');
        break;
      case 'completed':
      case 'cancelled':
        _navigateToDetails(serviceId);
        break;
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(servicesViewModelProvider.notifier).loadMore();
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    Future.microtask(() => _fetchServices());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final servicesAsync = ref.watch(servicesViewModelProvider);
    final isLoadingMore = ref.watch(servicesLoadingMoreProvider);

    return servicesAsync.when(
      data: (services) {
        if (services.isEmpty) {
          return Center(
            child: Text(
              "No ${widget.status.replaceAll('_', ' ')} services found.",
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () => _fetchServices(),
          child: ListView.separated(
            controller: _scrollController,
            padding: const EdgeInsets.only(
              top: AppDimens.sm,
              left: AppDimens.screenHPadding,
              right: AppDimens.screenHPadding,
              bottom: AppDimens.screenHPadding,
            ),
            itemCount: services.length + (isLoadingMore ? 1 : 0),
            separatorBuilder: (context, index) {
              if (index < services.length - 1) {
                return const SizedBox(height: AppDimens.md);
              }
              return const SizedBox.shrink();
            },
            itemBuilder: (context, index) {
              if (index < services.length) {
                final service = services[index];
                return _ServiceCard(
                  status: service.status,
                  title: service.title,
                  timeAgo: service.assignedAt.timeAgo,
                  location: service.locationText?.toString() ?? 'N/A',
                  price: service.price,
                  category: service.categoryName ?? 'N/A',
                  onCardTap: () => _navigateToDetails(service.id),
                  onPressed: () => _serviceAction(service.id),
                );
              } else {
                return const PaginationLoading();
              }
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          Center(child: Text('Error: ${error.toString()}')),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final String status;
  final String title;
  final String timeAgo;
  final String location;
  final double price;
  final String category;
  final VoidCallback onCardTap;
  final VoidCallback onPressed;

  const _ServiceCard({
    required this.status,
    required this.title,
    required this.timeAgo,
    required this.location,
    required this.price,
    required this.category,
    required this.onCardTap,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    String buttonLabel;
    Color badgeColor;
    Color badgeTextColor;
    Color badgeBorderColor;

    switch (status) {
      case 'to_do':
        buttonLabel = 'Move to In Progress';
        badgeColor = const Color(0xFFFDF2F8);
        badgeTextColor = const Color(0xFF9D174D);
        badgeBorderColor = const Color(0xFFFBCFE8);
        break;
      case 'in_progress':
        buttonLabel = 'Mark as Completed';
        badgeColor = const Color(0xFFF7FEE7);
        badgeTextColor = const Color(0xFF4D7C0F);
        badgeBorderColor = const Color(0xFFBEF264);
        break;
      case 'cancelled':
        buttonLabel = 'View Details';
        badgeColor = const Color(0xFFFEF2F2);
        badgeTextColor = const Color(0xFFDC2626);
        badgeBorderColor = const Color(0xFFFECACA);
        break;
      case 'completed':
      default:
        buttonLabel = 'View Details';
        badgeColor = const Color(0xFFF0FDF4);
        badgeTextColor = const Color(0xFF166534);
        badgeBorderColor = const Color(0xFFBBF7D0);
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.cardBorder.withOpacity(0.8)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onCardTap,
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.mdLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                    border: Border.all(color: badgeBorderColor),
                  ),
                  child: Text(
                    status
                        .split("_")
                        .map((e) => e[0].toUpperCase() + e.substring(1))
                        .join(" "),
                    style: TextStyle(
                      color: badgeTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.md),

                // Title and Time Ago
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimens.sm),
                    Text(
                      timeAgo,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.md),

                // Location | Price | Category
                TaskBriefInfoRow(
                  locationText: location,
                  budgetPrice: price,
                  categoryName: category,
                  currency: "AUD",
                ),

                const SizedBox(height: AppDimens.lg),

                // Action Button
                PrimaryButton(
                  label: buttonLabel,
                  onPressed: onPressed,
                  height: 48,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(height: 16, width: 1.2, color: AppColors.cardBorder);
  }
}
