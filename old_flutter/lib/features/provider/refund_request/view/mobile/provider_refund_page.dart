import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests/get_refund_requests_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/viewmodel/refund_request_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/tab_bars/custom_tab_view.dart';

class ProviderRefundPage extends ConsumerStatefulWidget {
  const ProviderRefundPage({super.key});

  @override
  ConsumerState<ProviderRefundPage> createState() => _ProviderRefundPageState();
}

class _ProviderRefundPageState extends ConsumerState<ProviderRefundPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SecondaryAppBar(title: "Refund Request"),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomTabView(
          tabs: const ["All", "Pending", "Approved", "Rejected"],
          pages: const [
            RefundRequestList(),
            RefundRequestList(status: "pending"),
            RefundRequestList(status: "approved"),
            RefundRequestList(status: "rejected"),
          ],
        ),
      ),
    );
  }
}

class RefundRequestList extends ConsumerStatefulWidget {
  final String? status;

  const RefundRequestList({super.key, this.status});

  @override
  ConsumerState<RefundRequestList> createState() => _RefundRequestListState();
}

class _RefundRequestListState extends ConsumerState<RefundRequestList> {
  late final ScrollController _scrollController;

  final Map<int, TableColumnWidth> _columnWidths = const {
    0: FlexColumnWidth(2.2), // ID
    1: FlexColumnWidth(4.5), // Client
    2: FlexColumnWidth(3.5), // Amount
    3: FlexColumnWidth(2.5), // Details
  };

  void _fetchInitial() {
    Future.microtask(() {
      if (mounted) {
        ref
            .read(refundRequestViewModelProvider.notifier)
            .getRefundRequests(status: widget.status);
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref
          .read(refundRequestViewModelProvider.notifier)
          .loadMoreRefundRequests();
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _fetchInitial();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final refundState = ref.watch(refundRequestViewModelProvider);
    final isLoadingMore = ref.watch(refundRequestLoadingMoreProvider);

    return refundState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 40),
            const SizedBox(height: AppDimens.sm),
            const Text(
              'Failed to load refund requests',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppDimens.sm),
            TextButton(onPressed: _fetchInitial, child: const Text('Retry')),
          ],
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const Center(
            child: Text(
              "No refund requests found",
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _fetchInitial(),
          child: Column(
            children: [
              // Table Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.screenHPadding,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.md,
                    vertical: AppDimens.smMd,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F4F7),
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  ),
                  child: Table(
                    columnWidths: _columnWidths,
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    children: [
                      TableRow(
                        children: [
                          const TableCell(
                            child: Text("ID", style: _headerStyle),
                          ),
                          const TableCell(
                            child: Text("Client", style: _headerStyle),
                          ),
                          const TableCell(
                            child: Text("Amount", style: _headerStyle),
                          ),
                          const TableCell(
                            child: Text(
                              "Details",
                              textAlign: TextAlign.end,
                              style: _headerStyle,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Table Rows
              Expanded(
                child: ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.screenHPadding,
                  ),
                  itemCount: items.length + (isLoadingMore ? 1 : 0),
                  separatorBuilder: (context, index) {
                    if (index < items.length - 1) {
                      return const Divider(
                        color: AppColors.divider,
                        thickness: 1,
                        height: 1,
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  itemBuilder: (context, index) {
                    if (index < items.length) {
                      final item = items[index];
                      return RefundRequestRow(
                        item: item,
                        columnWidths: _columnWidths,
                      );
                    } else {
                      return PaginationLoading();
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static const _headerStyle = TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: AppDimens.fontMd,
    color: AppColors.textPrimary,
  );
}

class RefundRequestRow extends StatefulWidget {
  final RefundRequest item;
  final Map<int, TableColumnWidth> columnWidths;

  const RefundRequestRow({
    super.key,
    required this.item,
    required this.columnWidths,
  });

  @override
  State<RefundRequestRow> createState() => _RefundRequestRowState();
}

class _RefundRequestRowState extends State<RefundRequestRow> {
  void _handleAction() {
    context.push(
      RouteNames.providerRefundRequest +
          RouteNames.providerRefundRequestDetails.replaceFirst(
            ':refundId',
            widget.item.id,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Formatting data for the row
    final shortId =
        '#${widget.item.id.length > 4 ? widget.item.id.substring(widget.item.id.length - 4).toUpperCase() : widget.item.id.toUpperCase()}';
    final formattedAmount = '\$${widget.item.amount.toStringAsFixed(2)}';
    ;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
      child: Table(
        columnWidths: widget.columnWidths,
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            children: [
              TableCell(child: Text(shortId, style: _rowStyle)),
              TableCell(child: Text(widget.item.clientName, style: _rowStyle)),
              TableCell(child: Text(formattedAmount, style: _rowStyle)),
              TableCell(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: _handleAction,
                    icon: const Icon(
                      Icons.chevron_right,
                      size: AppDimens.iconLg,
                      color: Color(0xFF3366CC), // Primary Blue from image
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static const _rowStyle = TextStyle(
    fontSize: AppDimens.fontMd,
    color: AppColors.textBlack,
  );
}
