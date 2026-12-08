import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../routing/route_names.dart';
import '../../../../../../shared/constants/service_filter.dart';
import '../../../../../../shared/widgets/no_data_widget.dart';
import '../../../../posted_tasks/model/get_requested_services/get_requested_services_request.dart';
import '../../view_model/my_request_state.dart';
import '../../view_model/services_view_model.dart';
import 'widgets/custom_tab_item.dart';
import 'widgets/service_card.dart';

class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollCtrl.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = ref.read(servicesProvider.notifier);

      viewModel.page = 1;
      viewModel.total = 0;

      final filter =
          ref.read(servicesProvider).value?.filter ?? ServiceFilter.requested;

      _fetchServices(filter);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(servicesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Services')),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTabBar(state.value ?? MyRequestState()),

            Expanded(
              child: state.when(
                data: (MyRequestState data) {
                  if (data.data.isEmpty) {
                    return const NoDataWidget();
                  }

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          controller: _scrollCtrl,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          itemCount: data.data.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 20),
                          itemBuilder: (context, index) {
                            final service = data.data[index];

                            return ServiceCard(
                              service: service,
                              onTap: () {
                                context.push(
                                  RouteNames.seekerServiceDetails.replaceFirst(
                                    ':id',
                                    service.id,
                                  ),
                                  extra: service.id,
                                );
                              },
                            );
                          },
                        ),
                      ),

                      if (data.isLoading)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(),
                        ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const NoDataWidget(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  SingleChildScrollView _buildTabBar(MyRequestState state) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          CustomTabItem(
            text: 'Requested',
            isSelected: state.filter == ServiceFilter.requested,
            color: AppColors.status['posted'],
            onTap: () => _onChangeTab(ServiceFilter.requested),
          ),

          const SizedBox(width: 10),

          CustomTabItem(
            text: 'In Progress',
            isSelected: state.filter == ServiceFilter.inProgress,
            color: AppColors.status['selected'],
            onTap: () => _onChangeTab(ServiceFilter.inProgress),
          ),

          const SizedBox(width: 10),

          CustomTabItem(
            text: 'Completed',
            isSelected: state.filter == ServiceFilter.completed,
            color: AppColors.status[ServiceFilter.completed],
            onTap: () => _onChangeTab(ServiceFilter.completed),
          ),

          const SizedBox(width: 10),

          CustomTabItem(
            text: 'Cancelled',
            isSelected: state.filter == ServiceFilter.cancelled,
            color: AppColors.status[ServiceFilter.cancelled],
            onTap: () => _onChangeTab(ServiceFilter.cancelled),
          ),
        ],
      ),
    );
  }

  void _onChangeTab(String filter) {
    final state = ref.read(servicesProvider);
    if (state is AsyncLoading) return;

    final viewModel = ref.read(servicesProvider.notifier);

    viewModel.page = 1;
    viewModel.total = 0;

    viewModel.setFilter(filter);

    _fetchServices(filter);
  }

  Future<void> _fetchServices(String filter) async {
    final notifier = ref.read(servicesProvider.notifier);

    final request = GetRequestedServicesRequest(
      status: filter,
      page: notifier.page,
      limit: notifier.limit,
    );

    await notifier.fetchMyRequests(request);
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;

    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent) {
      final viewModel = ref.read(servicesProvider.notifier);
      final state = ref.read(servicesProvider);

      final currentState = state.value;

      if (currentState == null) return;

      if (viewModel.total > currentState.data.length &&
          !currentState.isLoading) {
        final request = GetRequestedServicesRequest(
          status: currentState.filter,
          page: viewModel.page,
          limit: viewModel.limit,
        );

        viewModel.fetchMyRequestsMore(request);
      }
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }
}
