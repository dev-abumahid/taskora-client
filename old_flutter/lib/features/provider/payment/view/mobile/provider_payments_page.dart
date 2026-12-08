import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/model/provider_payment_item.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/viewmodel/provider_payment_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/tab_bars/custom_tab_view.dart';
import 'package:url_launcher/url_launcher.dart';

class ProviderPaymentsPage extends ConsumerStatefulWidget {
  const ProviderPaymentsPage({super.key});

  @override
  ConsumerState<ProviderPaymentsPage> createState() =>
      _ProviderPaymentsPageState();
}

class _ProviderPaymentsPageState extends ConsumerState<ProviderPaymentsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SecondaryAppBar(title: "Payment"),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomTabView(
          tabs: const ["Paid", "Pending", "Refunded"],
          onTabChanged: (index) {
            const statuses = ["paid", "pending", "refunded"];
            ref
                .read(
                  providerPaymentListViewModelProvider(statuses[index]).notifier,
                )
                .getPayments(status: statuses[index]);
          },
          pages: const [
            PaymentList(status: "paid"),
            PaymentList(status: "pending"),
            PaymentList(status: "refunded"),
          ],
        ),
      ),
    );
  }
}

class PaymentList extends ConsumerStatefulWidget {
  final String status;

  const PaymentList({super.key, required this.status});

  @override
  ConsumerState<PaymentList> createState() => _PaymentListState();
}

class _PaymentListState extends ConsumerState<PaymentList> {
  late final ScrollController _scrollController;

  final Map<int, TableColumnWidth> _columnWidths = const {
    0: FlexColumnWidth(2.2), // ID
    1: FlexColumnWidth(4), // Client
    2: FlexColumnWidth(3.5), // Amount
    3: FlexColumnWidth(2.5), // Invoice/Details
  };

  void _fetchInitial() {
    Future.microtask(() {
      if (mounted) {
        ref
            .read(providerPaymentListViewModelProvider(widget.status).notifier)
            .getPayments(status: widget.status);
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref
          .read(providerPaymentListViewModelProvider(widget.status).notifier)
          .loadMorePayments();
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
    final bool isPaid = widget.status == "paid";
    final paymentState = ref.watch(
      providerPaymentListViewModelProvider(widget.status),
    );
    final isLoadingMore = ref.watch(
      providerPaymentLoadingMoreProvider(widget.status),
    );

    return paymentState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 40),
            const SizedBox(height: AppDimens.sm),
            const Text(
              'Failed to load payments',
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
              'No payments found.',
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
                            child: Text(
                              "ID",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: AppDimens.fontMd,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const TableCell(
                            child: Text(
                              "Client",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: AppDimens.fontMd,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const TableCell(
                            child: Text(
                              "Amount",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: AppDimens.fontMd,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          TableCell(
                            child: Text(
                              isPaid ? "Invoice" : "Details",
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: AppDimens.fontMd,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.sm),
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
                      return PaymentRow(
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
}

class PaymentRow extends StatefulWidget {
  final ProviderPaymentItem item;
  final Map<int, TableColumnWidth> columnWidths;

  const PaymentRow({super.key, required this.item, required this.columnWidths});

  @override
  State<PaymentRow> createState() => _PaymentRowState();
}

class _PaymentRowState extends State<PaymentRow> {
  Future<void> _openInvoice() async {
    final rawUrl = widget.item.invoiceUrl;
    if (rawUrl == null || rawUrl.trim().isEmpty) return;

    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null) return;

    try {
      // First attempt using platform default launcher mode (works best across Web, iOS, and Android)
      final launched = await launchUrl(uri, mode: LaunchMode.platformDefault);

      // Fallback attempt with external application if default mode fails
      if (!launched) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Failed to launch invoice URL: $e');
    }
  }

  void _handleAction(bool isPaid) {
    if (isPaid) {
      _openInvoice();
    } else {
      context.push(
        RouteNames.providerPayment +
            RouteNames.providerPaymentDetails.replaceAll(
              ":jobId",
              widget.item.jobId,
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isPaid = widget.item.invoiceUrl != null;
    final shortId =
        '#${widget.item.id.length > 4 ? widget.item.id.substring(widget.item.id.length - 4).toUpperCase() : widget.item.id.toUpperCase()}';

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
                  shortId,
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textBlack,
                  ),
                ),
              ),
              TableCell(
                child: Text(
                  widget.item.clientName,
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textBlack,
                  ),
                ),
              ),
              TableCell(
                child: Text(
                  currencyFormat(widget.item.currency, widget.item.amount),
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textBlack,
                  ),
                ),
              ),
              TableCell(
                child: Align(
                  alignment: Alignment.center,
                  child: InkWell(
                    onTap: () => _handleAction(isPaid),
                    child: Container(
                      padding: const EdgeInsets.all(AppDimens.sm),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                      ),
                      child: Icon(
                        isPaid
                            ? Icons.file_download_outlined
                            : Icons.visibility_outlined,
                        size: AppDimens.iconMd,
                        color: AppColors.primary,
                      ),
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
}
