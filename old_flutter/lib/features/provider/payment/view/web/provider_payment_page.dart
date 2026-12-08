import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/model/provider_payment_item.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/viewmodel/provider_payment_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:url_launcher/url_launcher.dart';

// ── Tab definitions ────────────────────────────────────────────────────────────
const _tabLabels = ['Paid', 'Pending', 'Refunded'];
const _tabStatuses = ['paid', 'pending', 'refunded'];

class ProviderPaymentPage extends StatelessWidget {
  const ProviderPaymentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageBar(title: 'Payments'),
          SizedBox(height: AppDimens.xl),
          _PaymentContent(),
        ],
      ),
    );
  }
}

// ── Main content ───────────────────────────────────────────────────────────────
class _PaymentContent extends ConsumerWidget {
  const _PaymentContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(providerPaymentSummaryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        summaryAsync.when(
          loading: () => const _SummaryCardRow(
            totalEarnings: null,
            totalPending: null,
            totalRefunded: null,
          ),
          error: (_, __) => const SizedBox.shrink(),
          data: (summary) => _SummaryCardRow(
            totalEarnings: summary.totalEarnings,
            totalPending: summary.totalPending,
            totalRefunded: summary.totalRefunded,
          ),
        ),
        const SizedBox(height: AppDimens.xl),
        const _PaymentTabbedTable(),
      ],
    );
  }
}

// ── Summary cards row ─────────────────────────────────────────────────────────
class _SummaryCardRow extends StatelessWidget {
  final double? totalEarnings;
  final double? totalPending;
  final double? totalRefunded;

  const _SummaryCardRow({
    required this.totalEarnings,
    required this.totalPending,
    required this.totalRefunded,
  });

  @override
  Widget build(BuildContext context) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    return Flex(
      direction: isMobileOrTablet ? Axis.vertical : Axis.horizontal,
      spacing: AppDimens.md,
      children: [
        _buildCardWrapper(
          isMobileOrTablet: isMobileOrTablet,
          child: _SummaryCard(
            label: 'Total Earnings',
            amount: totalEarnings,
            subLabelColor: AppColors.success,
            iconBg: const Color(0xFFE8F5E9),
            icon: Icons.trending_up_rounded,
            iconColor: AppColors.success,
          ),
        ),
        _buildCardWrapper(
          isMobileOrTablet: isMobileOrTablet,
          child: _SummaryCard(
            label: 'Pending',
            amount: totalPending,
            iconBg: const Color(0xFFE8EAF6),
            icon: Icons.access_time_rounded,
            iconColor: const Color(0xFF5C6BC0),
          ),
        ),
        _buildCardWrapper(
          isMobileOrTablet: isMobileOrTablet,
          child: _SummaryCard(
            label: 'Refunded',
            amount: totalRefunded,
            iconBg: const Color(0xFFFCE4EC),
            icon: Icons.monetization_on_outlined,
            iconColor: const Color(0xFFE53935),
          ),
        ),
      ],
    );
  }

  Widget _buildCardWrapper({
    required bool isMobileOrTablet,
    required Widget child,
  }) {
    if (isMobileOrTablet) {
      return SizedBox(width: double.infinity, child: child);
    }
    return Expanded(child: child);
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double? amount;
  final String? subLabel;
  final Color? subLabelColor;
  final Color iconBg;
  final IconData icon;
  final Color iconColor;

  const _SummaryCard({
    required this.label,
    required this.amount,
    this.subLabel,
    this.subLabelColor,
    required this.iconBg,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: AppDimens.xs),
                Text(
                  amount != null ? currencyFormat("AUD", amount!) : "-",
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (subLabel != null) ...[
                  const SizedBox(height: AppDimens.xs),
                  Text(
                    subLabel!,
                    style: TextStyle(
                      fontSize: AppDimens.fontSm,
                      color: subLabelColor ?? AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
        ],
      ),
    );
  }
}

// ── Tabbed table ───────────────────────────────────────────────────────────────
class _PaymentTabbedTable extends ConsumerStatefulWidget {
  const _PaymentTabbedTable();

  @override
  ConsumerState<_PaymentTabbedTable> createState() =>
      _PaymentTabbedTableState();
}

class _PaymentTabbedTableState extends ConsumerState<_PaymentTabbedTable>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int _lastIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabLabels.length, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging && _tabController.index != _lastIndex) {
      _lastIndex = _tabController.index;
      _fetchCurrentTab();
    }
  }

  void _fetchCurrentTab() {
    final status = _tabStatuses[_tabController.index];
    ref
        .read(providerPaymentListViewModelProvider(status).notifier)
        .getPayments(status: status);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF0F2F8),
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          ),
          padding: const EdgeInsets.all(4),
          child: TabBar(
            controller: _tabController,
            onTap: (index) {
              _lastIndex = index;
              final status = _tabStatuses[index];
              ref
                  .read(providerPaymentListViewModelProvider(status).notifier)
                  .getPayments(status: status);
            },
            dividerColor: Colors.transparent,
            indicator: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.textPrimary,
            labelStyle: const TextStyle(
              fontSize: AppDimens.fontMd,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: AppDimens.fontMd,
              fontWeight: FontWeight.w500,
            ),
            tabs: _tabLabels.map((l) => Tab(text: l)).toList(),
          ),
        ),
        const SizedBox(height: AppDimens.lg),
        SizedBox(
          height: 500, // <--- Single explicit height for the table card
          child: TabBarView(
            controller: _tabController,
            physics: const NeverScrollableScrollPhysics(),
            children: _tabStatuses
                .map((s) => _PaymentTableView(status: s))
                .toList(),
          ),
        ),
      ],
    );
  }
}

// ── Per-tab table ─────────────────────────────────────────────────────────────
class _PaymentTableView extends ConsumerStatefulWidget {
  final String status;
  const _PaymentTableView({required this.status});

  @override
  ConsumerState<_PaymentTableView> createState() => _PaymentTableViewState();
}

class _PaymentTableViewState extends ConsumerState<_PaymentTableView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(providerPaymentListViewModelProvider(widget.status).notifier)
          .getPayments(status: widget.status);
    });
  }

  // In _PaymentTableViewState
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final listState = ref.watch(
      providerPaymentListViewModelProvider(widget.status),
    );
    final isLoadingMore = ref.watch(
      providerPaymentLoadingMoreProvider(widget.status),
    );
    final viewModel = ref.read(
      providerPaymentListViewModelProvider(widget.status).notifier,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      padding: const EdgeInsets.all(AppDimens.lg),
      child: listState.when(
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
              TextButton(
                onPressed: () => ref
                    .read(
                      providerPaymentListViewModelProvider(
                        widget.status,
                      ).notifier,
                    )
                    .getPayments(status: widget.status),
                child: const Text('Retry'),
              ),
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

          return NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification scrollInfo) {
              if (scrollInfo.metrics.pixels >=
                  scrollInfo.metrics.maxScrollExtent - 200) {
                if (viewModel.hasMore && !isLoadingMore) {
                  viewModel.loadMorePayments();
                }
              }
              return false;
            },
            child: Column(
              children: [
                Expanded(
                  child: _PaymentDataTable(items: items, status: widget.status),
                ),
                if (isLoadingMore)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Data table ────────────────────────────────────────────────────────────────
class _PaymentDataTable extends StatelessWidget {
  final List<ProviderPaymentItem> items;
  final String status;

  const _PaymentDataTable({required this.items, required this.status});

  @override
  Widget build(BuildContext context) {
    final isPaid = status == 'paid';
    final isRefunded = status == 'refunded';

    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          height: constraints.maxHeight,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical, // <--- Enables vertical scrolling
            physics: const AlwaysScrollableScrollPhysics(),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: AppColors.divider),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFFF5F7FA),
                    ),
                    headingTextStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: AppDimens.fontMd,
                      color: AppColors.textPrimary,
                    ),
                    dataTextStyle: const TextStyle(
                      fontSize: AppDimens.fontMd,
                      color: AppColors.textPrimary,
                    ),
                    columnSpacing: 24,
                    columns: [
                      const DataColumn(label: Text('ID')),
                      const DataColumn(label: Text('Title')),
                      const DataColumn(label: Text('Client')),
                      const DataColumn(label: Text('Date')),
                      const DataColumn(label: Text('Amount')),
                      if (!isRefunded) const DataColumn(label: Text('Status')),
                      DataColumn(
                        label: Text(
                          isPaid
                              ? 'Invoice'
                              : isRefunded
                              ? 'Details'
                              : 'Task Details',
                        ),
                      ),
                    ],
                    rows: items.asMap().entries.map((entry) {
                      final item = entry.value;
                      final shortId =
                          '#${item.id.length > 4 ? item.id.substring(0, 4).toUpperCase() : item.id.toUpperCase()}';

                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              shortId,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          DataCell(
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 200),
                              child: Text(
                                item.jobTitle,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          DataCell(Text(item.clientName)),
                          DataCell(
                            Text(
                              DateFormat('MMM d, yyyy').format(item.createdAt),
                            ),
                          ),
                          DataCell(
                            Text(currencyFormat(item.currency, item.amount)),
                          ),
                          if (!isRefunded)
                            DataCell(_StatusBadge(status: item.status)),
                          if (isPaid)
                            DataCell(
                              _InvoiceActions(invoiceUrl: item.invoiceUrl),
                            )
                          else
                            DataCell(
                              _ViewButton(
                                onTap: () => context.push(
                                  RouteNames.providerFeedDetails.replaceFirst(
                                    ':feedId',
                                    item.jobId,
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
        );
      },
    );
  }
}

// ── Status badge ──────────────────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final lower = status.toLowerCase();

    final Color bg;
    final Color textColor;
    final String label;

    switch (lower) {
      case 'paid':
        bg = const Color(0xFFE8F5FF);
        textColor = AppColors.primary;
        label = 'Paid';
      case 'completed':
        bg = const Color(0xFFE8F5FF);
        textColor = AppColors.primary;
        label = 'Completed';
      case 'pending':
        bg = const Color(0xFFFFF8E1);
        textColor = const Color(0xFFF59E0B);
        label = 'Pending';
      case 'in_progress':
      case 'inprogress':
        bg = const Color(0xFFFFF8E1);
        textColor = const Color(0xFFF59E0B);
        label = 'In Progress';
      case 'refunded':
        bg = const Color(0xFFFCE4EC);
        textColor = const Color(0xFFE53935);
        label = 'Refunded';
      default:
        bg = const Color(0xFFF5F5F5);
        textColor = AppColors.textSecondary;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
        border: Border.all(color: textColor.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: AppDimens.fontSm,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}

// ── Invoice action buttons ────────────────────────────────────────────────────
class _InvoiceActions extends StatelessWidget {
  final String? invoiceUrl;
  const _InvoiceActions({this.invoiceUrl});

  Future<void> _open() async {
    if (invoiceUrl == null || invoiceUrl!.isEmpty) return;
    final uri = Uri.tryParse(invoiceUrl!);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasUrl = invoiceUrl != null && invoiceUrl!.isNotEmpty;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _IconBtn(
          icon: Icons.visibility_outlined,
          color: AppColors.primary,
          onTap: hasUrl ? _open : null,
        ),
        const SizedBox(width: AppDimens.xs),
        _IconBtn(
          icon: Icons.download_outlined,
          color: AppColors.primary,
          onTap: hasUrl ? _open : null,
        ),
      ],
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _IconBtn({required this.icon, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

// ── View > button ─────────────────────────────────────────────────────────────
class _ViewButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ViewButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              'View',
              style: TextStyle(
                fontSize: AppDimens.fontMd,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(width: 4),
            Icon(Icons.chevron_right, size: 16, color: AppColors.textPrimary),
          ],
        ),
      ),
    );
  }
}
