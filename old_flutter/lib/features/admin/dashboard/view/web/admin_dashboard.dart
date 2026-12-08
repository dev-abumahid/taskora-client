import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_dashboard_summary/get_dashboard_summary_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_job_overview_charts/get_job_overview_charts_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_monthly_revenue_charts/get_monthly_revenue_charts_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/model/get_recent_activity_list/get_recent_activity_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/view/web/widgets/bar_group_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/view/web/widgets/revenue_line.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/viewmodel/admin_dashboard_viewmodel.dart'; // Ensure correct import path
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryState = ref.watch(dashboardSummaryViewModelProvider);
    final revenueChartState = ref.watch(monthlyRevenueChartViewModelProvider);
    final jobChartState = ref.watch(jobOverviewChartViewModelProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageBar(title: "Dashboards"),
          const SizedBox(height: AppDimens.lg),

          summaryState.when(
            data: (data) => _SummaryCardRow(data: data),
            loading: () => const _SummaryCardRow(data: null),
            error: (err, _) => const _SummaryCardRow(data: null),
          ),
          const SizedBox(height: AppDimens.lg),

          Row(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: revenueChartState.when(
                  data: (data) => data != null
                      ? _RevenueChartCard(revenueData: data)
                      : const SizedBox(
                          height: 350,
                          child: Center(
                            child: Text("No revenue data available"),
                          ),
                        ),
                  loading: () => const SizedBox(
                    height: 350,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, _) => SizedBox(
                    height: 350,
                    child: Text("Revenue Chart Error: $err"),
                  ),
                ),
              ),

              // Right Column: Jobs Overview Card
              Expanded(
                child: jobChartState.when(
                  data: (data) => data != null
                      ? _JobChartCard(jobData: data)
                      : const SizedBox(
                          height: 350,
                          child: Center(child: Text("No job data available")),
                        ),
                  loading: () => const SizedBox(
                    height: 350,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, _) => SizedBox(
                    height: 350,
                    child: Text("Job Chart Error: $err"),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.lg),

          // Recent Activity Table
          const RecentActivityTable(),
          const SizedBox(height: AppDimens.lg),
        ],
      ),
    );
  }
}

class RecentActivityTable extends ConsumerWidget {
  const RecentActivityTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Watch the paginated activity state
    final activityState = ref.watch(paginatedRecentActivityViewModelProvider);

    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Table Header Title Block
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "Recent Activity",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // 2. Render State UI layers elegantly using when()
          Expanded(
            child: activityState.when(
              data: (stateData) {
                if (stateData.items.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text("No recent activities found."),
                    ),
                  );
                }

                // 3. Seamlessly inject your CustomPaginatedListView component
                return CustomPaginatedListView<RecentActivityItem>(
                  items: stateData.items,
                  hasMore: !stateData.hasReachedMax,
                  isLoadingMore: stateData.isLoadingMore,
                  onLoadMore: () async {
                    // Trigger your ViewModel next page pipeline cleanly
                    await ref
                        .read(paginatedRecentActivityViewModelProvider.notifier)
                        .fetchNextPage();
                  },
                  itemBuilder: (context, item) {
                    return _ActivityListTile(item: item);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "Error loading activities: $err",
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// CUSTOM LIST ITEM CARD LAYOUT
// =========================================================================
class _ActivityListTile extends StatelessWidget {
  final RecentActivityItem item;

  const _ActivityListTile({required this.item});

  @override
  Widget build(BuildContext context) {
    // Basic date formatting safely parseable from String dates
    String formattedDate = item.createdAt.toIso8601String();
    try {
      final parsedDate = DateTime.parse(item.createdAt.toIso8601String());
      formattedDate = DateFormat('MMM dd, yyyy • hh:mm a').format(parsedDate);
    } catch (_) {}

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.history_toggle_off_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ),
        title: Text(
          item.actorName,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            item.action ?? "Action not describable",
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        trailing: Text(
          formattedDate,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ),
    );
  }
}

class _RevenueChartCard extends ConsumerWidget {
  final GetMonthlyRevenueChartsResponseData revenueData;

  const _RevenueChartCard({required this.revenueData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 🟢 Read the active year selection directly from the notifier state tracking instance
    final int selectedYear = ref
        .watch(monthlyRevenueChartViewModelProvider.notifier)
        .selectedYear;

    final List<ReusableLineData> linePoints = revenueData.monthlyRevenue
        .asMap()
        .entries
        .map(
          (entry) => ReusableLineData(
            x: entry.key.toDouble(),
            y: entry.value.value,
            label: entry.value.month,
          ),
        )
        .toList();

    return _BaseChartCard(
      title: "Revenue",
      subtitle: "Monthly platform revenue",
      selectedYear:
          selectedYear, // 🟢 Overridden with UI state tracking year instead of api response payload data
      percentageChange: revenueData.revenueChangePercent,
      chartChild: GenericRevenueChart(dataPoints: linePoints, maxY: 50000),
      onYearChanged: (year) {
        ref
            .read(monthlyRevenueChartViewModelProvider.notifier)
            .changeYear(year);
      },
    );
  }
}

class _JobChartCard extends ConsumerWidget {
  final GetJobOverviewChartsResponseData jobData;

  const _JobChartCard({required this.jobData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 🟢 Read the active year selection directly from the notifier state tracking instance
    final int selectedYear = ref
        .watch(jobOverviewChartViewModelProvider.notifier)
        .selectedYear;

    final List<ReusableBarGroupData> barGroups = jobData.jobsOverview
        .asMap()
        .entries
        .map(
          (entry) => ReusableBarGroupData(
            x: entry.key,
            groupLabel: entry.value.month,
            primaryValue: entry.value.completed,
            secondaryValue: entry.value.active,
          ),
        )
        .toList();

    return _BaseChartCard(
      title: "Jobs Overview",
      subtitle: "Completed vs active jobs",
      selectedYear:
          selectedYear, // 🟢 Overridden with UI state tracking year instead of api response payload data
      percentageChange: jobData.jobChangePercent,
      chartChild: GenericGroupedBarChart(
        groups: barGroups,
        tooltipYearLabel: selectedYear.toString(),
        primaryLegendLabel: "Completed",
        secondaryLegendLabel: "Active",
        maxY: 50,
      ),
      onYearChanged: (year) {
        ref.read(jobOverviewChartViewModelProvider.notifier).changeYear(year);
      },
    );
  }
}

class _BaseChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int selectedYear;
  final double percentageChange;
  final Widget chartChild;
  final ValueChanged<int> onYearChanged;

  const _BaseChartCard({
    required this.title,
    required this.subtitle,
    required this.selectedYear,
    required this.percentageChange,
    required this.chartChild,
    required this.onYearChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPositive = percentageChange >= 0;
    final int currentYear = DateTime.now().year;

    final List<int> yearsList = [];
    for (int y = currentYear; y >= 2025; y--) {
      yearsList.add(y);
    }

    if (!yearsList.contains(selectedYear)) {
      yearsList.add(selectedYear);
      yearsList.sort((a, b) => b.compareTo(a));
    }

    final List<DropdownMenuItem<String>> comboItems = yearsList.map((year) {
      return DropdownMenuItem<String>(
        value: year.toString(),
        child: Text(
          year.toString(),
          style: const TextStyle(fontSize: 13, color: Colors.black87),
        ),
      );
    }).toList();

    final int activeIndex = yearsList.indexOf(selectedYear);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              SizedBox(
                width: 110,
                child: CustomComboBox(
                  hintText: "Select Year",
                  items: comboItems,
                  selectedIndex: activeIndex >= 0 ? activeIndex : 0,
                  borderRadius: 6.0,
                  backgroundColor: Colors.white,
                  border: const BorderSide(color: Color(0xFFCBD5E1), width: 1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  onChanged: (index) {
                    // Pull the absolute target year from our list tracking array blueprint by index position
                    final targetYear = yearsList[index];
                    onYearChanged(targetYear);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPositive ? Icons.trending_up : Icons.trending_down,
                  size: 16,
                  color: isPositive ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 4),
                Text(
                  '${isPositive ? '+' : ''}${percentageChange.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: isPositive ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(height: 240, child: chartChild),
        ],
      ),
    );
  }
}

class _SummaryCardRow extends StatelessWidget {
  final GetDashboardSummaryResponseData? data;

  const _SummaryCardRow({required this.data});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: 'Total users',
            amount: data?.user.total.toDouble() ?? 0,
            subLabel:
                '${data?.user.seeker ?? 0} seekers · ${data?.user.provider ?? 0} providers',
            iconBg: const Color(0x3325AA04),
            icon: Icons.trending_up_rounded,
            iconColor: const Color(0xFF1E8449),
            isCurrency: false,
          ),
        ),
        const SizedBox(width: AppDimens.md),
        Expanded(
          child: _SummaryCard(
            label: 'Total Jobs',
            amount: data?.jobs.total.toDouble() ?? 0,
            subLabel:
                '${data?.jobs.seeker ?? 0} seekers · ${data?.jobs.provider ?? 0} providers',
            iconBg: const Color(0xFFFCE4EC),
            icon: Icons.monetization_on_outlined,
            iconColor: const Color(0xFF6D04AA),
            isCurrency: false,
          ),
        ),
        const SizedBox(width: AppDimens.md),
        Expanded(
          child: _SummaryCard(
            label: 'Total revenue',
            amount: data?.revenue.total.toDouble() ?? 0,
            subLabel:
                '${data?.revenue.seeker ?? 0} seekers · ${data?.revenue.provider ?? 0} providers',
            iconBg: const Color(0x3004AA9D),
            icon: Icons.sync_alt,
            iconColor: const Color(0xFF04AA9D),
            isCurrency: true,
            currency: data?.currency == "AUD" ? "AU \$" : data?.currency,
          ),
        ),
        const SizedBox(width: AppDimens.md),
        Expanded(
          child: _SummaryCard(
            label: 'Pending Verifications',
            amount: data?.pendingVerifications.total.toDouble() ?? 0,
            subLabel:
                '${data?.pendingVerifications.pending ?? 0} pendings · ${data?.pendingVerifications.verified ?? 0} verified',

            iconBg: const Color(0x33FAD43D),
            icon: Icons.gpp_maybe_outlined,
            iconColor: const Color(0xFFD4AC0D),
            isCurrency: false,
          ),
        ),
      ],
    );
  }
}

// =========================================================================
// SUMMARY INDIVIDUAL WIDGET CARD
// =========================================================================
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
