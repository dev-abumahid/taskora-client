import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/contacts_list.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests/get_refund_requests_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/viewmodel/refund_request_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';

class RefundRequestView extends StatelessWidget {
  const RefundRequestView({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.xl,
        children: [
          const PageBar(title: "Refund Request"),
          const Expanded(child: _RefundRequestTabbedContent()),
        ],
      ),
    );
  }
}

class _RefundRequestTabbedContent extends ConsumerWidget {
  const _RefundRequestTabbedContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(color: const Color(0xFFEBF0FA)),
            ),
            child: TabBar(
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                color: const Color(0xFFEBF0FA),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              ),
              indicatorColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: const Color(0xFF0E0E0E),
              unselectedLabelColor: const Color(0xFF0E0E0E),
              labelStyle: const TextStyle(
                fontSize: AppDimens.fontLg,
                fontWeight: FontWeight.w600,
              ),
              padding: const EdgeInsets.all(6),
              unselectedLabelStyle: const TextStyle(
                fontSize: AppDimens.fontLg,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
                Tab(
                  child: SizedBox(
                    width: 120,
                    child: Center(
                      child: Text("All", overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ),
                Tab(
                  child: SizedBox(
                    width: 120,
                    child: Center(
                      child: Text("Pending", overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ),
                Tab(
                  child: SizedBox(
                    width: 120,
                    child: Center(
                      child: Text("Approved", overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ),
                Tab(
                  child: SizedBox(
                    width: 120,
                    child: Center(
                      child: Text("Rejected", overflow: TextOverflow.ellipsis),
                    ),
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
                _RefundTableView(),
                _RefundTableView(status: "pending"),
                _RefundTableView(status: "approved"),
                _RefundTableView(status: "rejected"),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RefundTableView extends ConsumerStatefulWidget {
  final String? status;
  const _RefundTableView({this.status});

  @override
  ConsumerState<_RefundTableView> createState() => _RefundTableViewState();
}

class _RefundTableViewState extends ConsumerState<_RefundTableView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(refundRequestViewModelProvider.notifier)
          .getRefundRequests(status: widget.status);
    });
  }

  @override
  Widget build(BuildContext context) {
    final refundState = ref.watch(refundRequestViewModelProvider);
    final isLoadingMore = ref.watch(refundRequestLoadingMoreProvider);
    final viewModel = ref.read(refundRequestViewModelProvider.notifier);

    return refundState.when(
      data: (items) {
        if (items.isEmpty) {
          return const Center(child: Text("No refund requests found"));
        }

        return NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification scrollInfo) {
            if (scrollInfo.metrics.pixels >=
                scrollInfo.metrics.maxScrollExtent - 200) {
              if (viewModel.hasMore && !isLoadingMore) {
                viewModel.loadMoreRefundRequests();
              }
            }
            return false;
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.vertical,
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: constraints.maxWidth,
                        ),
                        child: Theme(
                          data: Theme.of(
                            context,
                          ).copyWith(dividerColor: AppColors.divider),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(
                                const Color(0x80E8E8E8),
                              ),
                              headingTextStyle: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                height: 1.2,
                              ),
                              columns: const [
                                DataColumn(label: Text('Title')),
                                DataColumn(label: Text('Client')),
                                DataColumn(label: Text('Amount')),
                                DataColumn(label: Text('Reason')),
                                DataColumn(label: Text('Status')),
                                DataColumn(label: Text('Date')),
                                DataColumn(label: Text('Details')),
                              ],
                              rows: items.map((refundItem) {
                                return DataRow(
                                  cells: [
                                    DataCell(Text(refundItem.jobTitle)),
                                    DataCell(Text(refundItem.clientName)),
                                    DataCell(Text('\$${refundItem.amount}')),
                                    DataCell(
                                      Text(
                                        refundItem.reason,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        refundItem.status.toUpperCase(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        DateFormat(
                                          'MMM dd, yyyy',
                                        ).format(refundItem.createdAt),
                                      ),
                                    ),
                                    DataCell(
                                      GestureDetector(
                                        onTap: () {
                                          context.push(
                                            RouteNames
                                                .providerRefundRequestDetails
                                                .replaceFirst(
                                                  ':refundId',
                                                  refundItem.id,
                                                ),
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppDimens.md,
                                            vertical: AppDimens.sm,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: AppColors.divider,
                                              width: 1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Text(
                                            'View >',
                                            style: TextStyle(
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (isLoadingMore)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text("Error: $error")),
    );
  }
}
