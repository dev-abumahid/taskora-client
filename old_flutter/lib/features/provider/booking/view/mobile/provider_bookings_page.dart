import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/model/booking_list_item.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/viewmodel/booking_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/tab_bars/custom_tab_view.dart';

class ProviderBookingsPage extends ConsumerStatefulWidget {
  const ProviderBookingsPage({super.key});

  @override
  ConsumerState<ProviderBookingsPage> createState() =>
      _ProviderBookingsPageState();
}

class _ProviderBookingsPageState extends ConsumerState<ProviderBookingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SecondaryAppBar(title: "Bookings"),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomTabView(
          tabs: const ["All", "Pending", "Processed", "Rejected"],
          pages: const [
            BookingList(),
            BookingList(status: "pending"),
            BookingList(status: "processed"),
            BookingList(status: "rejected"),
          ],
        ),
      ),
    );
  }
}

class BookingList extends ConsumerStatefulWidget {
  final String? status;

  const BookingList({super.key, this.status});

  @override
  ConsumerState<BookingList> createState() => _BookingListState();
}

class _BookingListState extends ConsumerState<BookingList> {
  late final ScrollController _scrollController;

  final Map<int, TableColumnWidth> _columnWidths = const {
    0: FlexColumnWidth(2.2), // Client
    1: FlexColumnWidth(4.5), // Category
    2: FlexColumnWidth(3.5), // Duration
    3: FlexColumnWidth(2.5), // Details
  };

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    // Lifecycle: Initial fetch for this tab's status
    _fetchInitial();
  }

  void _fetchInitial() {
    Future.microtask(() {
      if (mounted) {
        ref
            .read(bookingViewModelProvider.notifier)
            .getBookings(status: widget.status);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(bookingViewModelProvider.notifier).loadMoreBookings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingState = ref.watch(bookingViewModelProvider);
    final isLoadingMore = ref.watch(bookingLoadingMoreProvider);

    // final notifier = ref.read(bookingViewModelProvider.notifier);
    //
    // // Guard: Only show data if the VM is currently showing the status this tab wants.
    // // If we are switching tabs, show a loader while the VM refreshes.
    // if (notifier.currentStatus != widget.status) {
    //   return const Center(child: CircularProgressIndicator());
    // }

    return bookingState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 40),
            const SizedBox(height: AppDimens.sm),
            const Text(
              'Failed to load bookings',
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
              "No bookings found",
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
                          TableCell(
                            child: Text(
                              "Client",
                              textAlign: TextAlign.start,
                              style: _headerStyle,
                            ),
                          ),
                          const TableCell(
                            child: Text("Category", style: _headerStyle),
                          ),
                          const TableCell(
                            child: Text("Duration", style: _headerStyle),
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
                      return BookingRow(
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

class BookingRow extends StatefulWidget {
  final BookingListItem item;
  final Map<int, TableColumnWidth> columnWidths;

  const BookingRow({super.key, required this.item, required this.columnWidths});

  @override
  State<BookingRow> createState() => _BookingRowState();
}

class _BookingRowState extends State<BookingRow> {
  void _handleAction() {
    context.push(
      RouteNames.providerBookings +
          RouteNames.providerBookingDetails.replaceFirst(
            ':bookingId',
            widget.item.id,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
      child: Table(
        columnWidths: widget.columnWidths,
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            children: [
              TableCell(
                child: Text(
                  widget.item.clientName ?? 'N/A',
                  style: _rowStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TableCell(
                child: Text(
                  widget.item.categoryName ?? 'N/A',
                  style: _rowStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TableCell(
                child: Text(widget.item.durationLabel, style: _rowStyle),
              ),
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
