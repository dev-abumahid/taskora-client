import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/admin/payments/viewmodel/payment_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/widget/pagination_controller_widget.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/widget/app_data_table.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class AdminPayments extends ConsumerWidget {
  const AdminPayments({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryState = ref.watch(paymentSummaryViewModelProvider);
    final paymentsState = ref.watch(paymentListViewModelProvider);

    return Padding(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        children: [
          const PageBar(title: "Payments"),
          const SizedBox(height: AppDimens.lg),
          summaryState.when(
            data: (data) => _SummaryCardRow(
              totalEarnings: data?.platformRevenue,
              totalTransactions: data?.totalTransactions,
              totalRefunded: data?.totalRefunded,
              currency: data?.currency,
            ),
            loading: () => const _SummaryCardRow(
              totalEarnings: null,
              totalTransactions: null,
              totalRefunded: null,
              currency: null,
            ),
            error: (err, _) => Center(child: Text("Error: $err")),
          ),
          const SizedBox(height: AppDimens.lg),
          const FilterHeader(),
          const SizedBox(height: AppDimens.md),
          Expanded(
            child: paymentsState.when(
              data: (data) => Column(
                children: [
                  Expanded(
                    child: AppDataTable(
                      columns: const [
                        DataColumn(label: Text('ID')),
                        DataColumn(label: Text('Sender')),
                        DataColumn(label: Text('Type')),
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Amount')),
                      ],
                      rows: (data?.items ?? []).map((payment) {
                        return DataRow(
                          cells: [
                            DataCell(Text('#${payment.transactionId}')),
                            DataCell(Text(payment.senderName)),
                            DataCell(
                              Text(
                                payment.type.isNotEmpty
                                    ? "${payment.type[0].toUpperCase()}${payment.type.substring(1)}"
                                    : "",
                              ),
                            ),
                            DataCell(
                              Text(
                                DateFormat(
                                  'MMM dd, yyyy',
                                ).format(payment.date.toLocal()),
                              ),
                            ),
                            DataCell(
                              Text(
                                currencyFormat(
                                  payment.currency,
                                  payment.amount,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  if (data != null) ...[
                    const SizedBox(height: AppDimens.lg),
                    PaginationControls(
                      currentPage: data.page,
                      totalPages: data.totalPages,
                      onPageSelected: (page) => ref
                          .read(paymentListViewModelProvider.notifier)
                          .updateFilters(page: page),
                    ),
                  ],
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text("Error: $err")),
            ),
          ),
        ],
      ),
    );
  }
}

class FilterHeader extends ConsumerStatefulWidget {
  const FilterHeader({super.key});

  @override
  ConsumerState<FilterHeader> createState() => _FilterHeaderState();
}

class _FilterHeaderState extends ConsumerState<FilterHeader> {
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the provider to trigger rebuilds when state (and filters) change
    ref.watch(paymentListViewModelProvider);
    final filters = ref.read(paymentListViewModelProvider.notifier).filters;

    return Row(
      children: [
        Text(
          'Transaction History',
          style: TextStyle(
            fontSize: AppDimens.fontLg,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        SizedBox(
          width: 120,
          height: 40,
          child: CustomComboBox(
            selectedIndex: filters.month != null ? filters.month! - 1 : -1,
            hintText: "Month",
            items: const [
              DropdownMenuItem(value: "1", child: Text("January")),
              DropdownMenuItem(value: "2", child: Text("February")),
              DropdownMenuItem(value: "3", child: Text("March")),
              DropdownMenuItem(value: "4", child: Text("April")),
              DropdownMenuItem(value: "5", child: Text("May")),
              DropdownMenuItem(value: "6", child: Text("June")),
              DropdownMenuItem(value: "7", child: Text("July")),
              DropdownMenuItem(value: "8", child: Text("August")),
              DropdownMenuItem(value: "9", child: Text("September")),
              DropdownMenuItem(value: "10", child: Text("October")),
              DropdownMenuItem(value: "11", child: Text("November")),
              DropdownMenuItem(value: "12", child: Text("December")),
            ],
            border: const BorderSide(color: AppColors.cardBorder, width: 1),
            onChanged: (index) {
              ref
                  .read(paymentListViewModelProvider.notifier)
                  .updateFilters(month: index + 1, page: 1);
            },
          ),
        ),

        const SizedBox(width: AppDimens.sm),
        SizedBox(
          width: 120,
          height: 40,
          child: CustomComboBox(
            selectedIndex: filters.week != null ? filters.week! - 1 : -1,
            hintText: "Week",
            items: List.generate(
              53,
              (i) => DropdownMenuItem(
                value: (i + 1).toString(),
                child: Text("Week ${i + 1}"),
              ),
            ),
            border: const BorderSide(color: AppColors.cardBorder, width: 1),
            onChanged: (index) {
              ref
                  .read(paymentListViewModelProvider.notifier)
                  .updateFilters(week: index + 1, page: 1);
            },
          ),
        ),
        const SizedBox(width: AppDimens.sm),
        SizedBox(
          width: 150,
          height: 40,
          child: CustomComboBox(
            selectedIndex: filters.type == "payment"
                ? 0
                : (filters.type == "refund" ? 1 : -1),
            hintText: "Type",
            items: const [
              DropdownMenuItem(value: "payment", child: Text("Payment")),
              DropdownMenuItem(value: "refund", child: Text("Refund")),
            ],
            border: const BorderSide(color: AppColors.cardBorder, width: 1),
            onChanged: (index) {
              final type = index == 0 ? "payment" : "refund";
              ref
                  .read(paymentListViewModelProvider.notifier)
                  .updateFilters(type: type, page: 1);
            },
          ),
        ),
        const SizedBox(width: AppDimens.sm),
        TextButton.icon(
          onPressed: () {
            ref.read(paymentListViewModelProvider.notifier).resetFilters();
          },
          icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
          label: const Text('Reset'),
          style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _SummaryCardRow extends StatelessWidget {
  final double? totalEarnings;
  final int? totalTransactions;
  final double? totalRefunded;
  final String? currency;

  const _SummaryCardRow({
    required this.totalEarnings,
    required this.totalTransactions,
    required this.totalRefunded,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: 'Total Earnings',
            amount: totalEarnings,
            // subLabel: '+12% vs last month',
            subLabelColor: AppColors.success,
            iconBg: const Color(0xFFE8F5E9),
            icon: Icons.trending_up_rounded,
            iconColor: AppColors.success,
            isCurrency: true,
            currency: currency,
          ),
        ),
        const SizedBox(width: AppDimens.md),
        Expanded(
          child: _SummaryCard(
            label: 'Transactions',
            amount: totalTransactions?.toDouble(),
            // subLabel: '+12% vs last month',
            // subLabelColor: AppColors.success
            iconBg: const Color(0xFFE8EAF6),
            icon: Icons.sync_alt,
            iconColor: const Color(0xFF5C6BC0),
          ),
        ),
        const SizedBox(width: AppDimens.md),
        Expanded(
          child: _SummaryCard(
            label: 'Refunded',
            amount: totalRefunded,
            iconBg: const Color(0xFFFCE4EC),
            icon: Icons.monetization_on_outlined,
            iconColor: const Color(0xFFE53935),
            isCurrency: true,
            currency: currency,
          ),
        ),
      ],
    );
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
  final bool isCurrency;
  final String? currency;

  const _SummaryCard({
    required this.label,
    required this.amount,
    this.subLabel,
    this.subLabelColor,
    required this.iconBg,
    required this.icon,
    required this.iconColor,
    this.isCurrency = false,
    this.currency,
  });

  @override
  Widget build(BuildContext context) {
    String formatted;
    if (amount == null) {
      formatted = '—';
    } else {
      if (isCurrency) {
        final prefix = currency == 'AUD' ? 'AU \$' : '\$';
        formatted = '$prefix${NumberFormat('#,##0.00').format(amount! / 100)}';
      } else {
        formatted = NumberFormat('#,##0').format(amount);
      }
    }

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
                  formatted,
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
