import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../routing/route_names.dart';
import '../../../../../../shared/widgets/no_data_widget.dart';
import '../../../../posted_tasks/model/get_requested_services/get_requested_services_request.dart';
import '../../view_model/active_bidding_state.dart';
import '../../view_model/active_bidding_view_model.dart';
import 'widgets/active_bidding_card.dart';

class ActiveBiddingScreen extends ConsumerStatefulWidget {
  const ActiveBiddingScreen({super.key});

  @override
  ConsumerState<ActiveBiddingScreen> createState() =>
      _ActiveBiddingScreenState();
}

class _ActiveBiddingScreenState extends ConsumerState<ActiveBiddingScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollCtrl.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final notifier = ref.read(activeBiddingProvider.notifier);
      notifier.resetPagination();
      _fetchServices();
    });
  }

  Future<void> _fetchServices() async {
    final notifier = ref.read(activeBiddingProvider.notifier);

    final request = GetRequestedServicesRequest(
      status: "bidding",
      page: notifier.page,
      limit: notifier.limit,
    );

    await notifier.fetchServices(request);
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;

    final position = _scrollCtrl.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    final notifier = ref.read(activeBiddingProvider.notifier);

    final state = ref.read(activeBiddingProvider).value;

    if (state == null) return;
    if (state.isLoading) return;

    if (notifier.total <= state.data.length) return;

    final request = GetRequestedServicesRequest(
      status: "bidding",
      page: notifier.page,
      limit: notifier.limit,
    );

    await notifier.fetchServicesLoadMore(request);
  }

  @override
  Widget build(BuildContext context) {
    final biddingState = ref.watch(activeBiddingProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Active Bidding'),
        leading: InkWell(
          child: Icon(Icons.arrow_back_ios_new_rounded),
          onTap: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: biddingState.when(
          data: (ActiveBiddingState state) {
            if (state.data.isEmpty) return NoDataWidget();

            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    controller: _scrollCtrl,
                    itemBuilder: (context, index) {
                      final service = state.data[index];

                      return ActiveBiddingCard(
                        service: service,
                        onTap: () {
                          final inSeekerShell = GoRouterState.of(
                            context,
                          ).uri.path.startsWith(RouteNames.seekerHome);
                          final url = inSeekerShell
                              ? '${RouteNames.seekerHome}/service/${service.id}'
                              : RouteNames.seekerServiceDetails.replaceFirst(
                                  ':id',
                                  service.id,
                                );

                          context.push(url, extra: service.id);
                        },
                      );
                    },
                    separatorBuilder: (context, index) {
                      return SizedBox(height: 20);
                    },
                    itemCount: state.data.length,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                ),

                if (state.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(),
                  ),
              ],
            );
          },
          error: (Object error, StackTrace stackTrace) {
            return Center(
              child: Text(
                'No date found! Please try again later.',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  fontStyle: FontStyle.normal,
                ),
              ),
            );
          },
          loading: () {
            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }
}
