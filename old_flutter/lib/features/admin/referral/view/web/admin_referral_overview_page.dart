import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/date_picker_utils.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/referral_overview_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/referral_revenue_report_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/dialog/export_referral_report_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/viewmodel/admin_referral_overview_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class AdminReferralOverviewPage extends ConsumerStatefulWidget {
  const AdminReferralOverviewPage({super.key});

  @override
  ConsumerState<AdminReferralOverviewPage> createState() =>
      _AdminReferralOverviewPageState();
}

class _AdminReferralOverviewPageState
    extends ConsumerState<AdminReferralOverviewPage> {
  int _selectedPresetIndex = 0; // 0: 7D, 1: 30D, 2: Custom

  final NumberFormat _currencyFmt = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  Future<void> _pickDateRange(
    BuildContext context,
    AdminReferralAnalyticsState state,
  ) async {
    final picked = await showWebDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: state.fromDate, end: state.toDate),
    );

    if (picked != null) {
      setState(() => _selectedPresetIndex = 2);
      ref
          .read(adminReferralOverviewViewModelProvider.notifier)
          .setDateRange(picked.start, picked.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminReferralOverviewViewModelProvider);
    final isMobile = LayoutUtils.isMobile(context);
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    final horizontalPadding = isMobile
        ? AppDimens.md
        : (isMobileOrTablet ? AppDimens.lg : AppDimens.pageHPadding);
    final verticalPadding = isMobile ? AppDimens.md : AppDimens.xl;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          verticalPadding,
          horizontalPadding,
          verticalPadding * 1.5,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header with action buttons
            _buildPageHeader(context, state),
            const SizedBox(height: AppDimens.md),

            // Top Filter & Date Range Bar
            _buildFilterBar(context, state),
            const SizedBox(height: AppDimens.lg),

            if (state.isLoading && state.overview == null)
              Container(
                height: 400,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primaryNew,
                  ),
                ),
              )
            else if (state.error != null && state.overview == null)
              _buildErrorView(state.error!)
            else if (state.overview != null && state.revenueReport != null)
              _buildDashboardContent(
                context,
                state.overview!,
                state.revenueReport!,
              )
            else
              const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  Widget _buildPageHeader(
    BuildContext context,
    AdminReferralAnalyticsState state,
  ) {
    final isMobile = LayoutUtils.isMobile(context);

    return isMobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageBar(title: 'Referral Program Overview'),
              const SizedBox(height: AppDimens.xs),
              const Text(
                'Monitor referral conversion funnels, reward distributions, anti-fraud health, and platform net revenue reconciliation.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppDimens.fontMd,
                ),
              ),
              const SizedBox(height: AppDimens.md),
              PrimaryButton(
                label: 'Export Report',
                isOutlined: true,
                prefixIcon: Icons.file_download_outlined,
                onPressed: () => showExportReferralReportDialog(
                  context: context,
                  fromDate: state.fromDate,
                  toDate: state.toDate,
                ),
                textColor: AppColors.primaryNew,
                borderSide: const BorderSide(color: AppColors.primaryNew),
                height: 38,
                width: double.infinity,
                fontSize: 12.5,
              ),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PageBar(title: 'Referral Program Overview'),
                    const SizedBox(height: AppDimens.xs),
                    // const Text(
                    //   'Monitor referral conversion funnels, reward distributions, anti-fraud health, and platform net revenue reconciliation.',
                    //   style: TextStyle(
                    //     color: AppColors.textSecondary,
                    //     fontSize: AppDimens.fontMd,
                    //   ),
                    // ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimens.md),
              PrimaryButton(
                label: 'Export Report',
                isOutlined: true,
                prefixIcon: Icons.file_download_outlined,
                onPressed: () => showExportReferralReportDialog(
                  context: context,
                  fromDate: state.fromDate,
                  toDate: state.toDate,
                ),
                textColor: AppColors.primaryNew,
                borderSide: const BorderSide(color: AppColors.primaryNew),
                color: Colors.white,
                height: 38,
                width: null,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                borderRadius: BorderRadius.circular(8),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ],
          );
  }

  Widget _buildFilterBar(
    BuildContext context,
    AdminReferralAnalyticsState state,
  ) {
    final isMobile = LayoutUtils.isMobile(context);
    final dateFormat = DateFormat('dd MMM yyyy');
    final dateRangeStr =
        '${dateFormat.format(state.fromDate)} — ${dateFormat.format(state.toDate)}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _buildPresetChip(0, '7 Days', 7),
                    const SizedBox(width: 6),
                    _buildPresetChip(1, '30 Days', 30),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      color: AppColors.primaryNew,
                      onPressed: state.isLoading
                          ? null
                          : () {
                              ref
                                  .read(
                                    adminReferralOverviewViewModelProvider
                                        .notifier,
                                  )
                                  .loadAnalytics();
                            },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _pickDateRange(context, state),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 15,
                          color: Color(0xFF6B7280),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          dateRangeStr,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF374151),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                // Preset chips
                _buildPresetChip(0, 'Last 7 Days', 7),
                const SizedBox(width: 8),
                _buildPresetChip(1, 'Last 30 Days', 30),
                const SizedBox(width: 12),

                // Calendar range button
                InkWell(
                  onTap: () => _pickDateRange(context, state),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedPresetIndex == 2
                          ? AppColors.primaryNew.withValues(alpha: 0.08)
                          : const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _selectedPresetIndex == 2
                            ? AppColors.primaryNew
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 14,
                          color: _selectedPresetIndex == 2
                              ? AppColors.primaryNew
                              : const Color(0xFF6B7280),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          dateRangeStr,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _selectedPresetIndex == 2
                                ? AppColors.primaryNew
                                : const Color(0xFF374151),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),

                // Reload button
                if (state.isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryNew,
                      ),
                    ),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                    color: const Color(0xFF6B7280),
                    tooltip: 'Refresh Analytics',
                    onPressed: () {
                      ref
                          .read(adminReferralOverviewViewModelProvider.notifier)
                          .loadAnalytics();
                    },
                  ),
              ],
            ),
    );
  }

  Widget _buildPresetChip(int index, String label, int days) {
    final isSelected = _selectedPresetIndex == index;
    return InkWell(
      onTap: () {
        setState(() => _selectedPresetIndex = index);
        ref
            .read(adminReferralOverviewViewModelProvider.notifier)
            .setPreset(days);
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryNew : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardContent(
    BuildContext context,
    ReferralOverviewModel overview,
    ReferralRevenueReportModel report,
  ) {
    final isDesktop = LayoutUtils.isDesktop(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Combined Top KPI Grid (Pic 2 & Pic 1 consolidated without duplicates)
        _buildCombinedKpiSection(context, overview, report),
        const SizedBox(height: AppDimens.lg),

        // 2. Bottom Row: Conversion Funnel & Reward Distribution (Pic 3 at bottom)
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: _buildFunnelCard(overview)),
              const SizedBox(width: AppDimens.lg),
              Expanded(flex: 5, child: _buildRewardsLiabilityCard(overview)),
            ],
          )
        else
          Column(
            children: [
              _buildFunnelCard(overview),
              const SizedBox(height: AppDimens.lg),
              _buildRewardsLiabilityCard(overview),
            ],
          ),
      ],
    );
  }

  Widget _buildCombinedKpiSection(
    BuildContext context,
    ReferralOverviewModel overview,
    ReferralRevenueReportModel report,
  ) {
    final isDesktop = LayoutUtils.isDesktop(context);
    final isTablet = LayoutUtils.isTablet(context);
    final isNegativeProfit = report.netPlatformRevenue < 0;

    final cards = [
      _buildUnifiedMetricCard(
        title: 'Total Referrals',
        value: '${overview.referrals.totalReferrals}',
        badge:
            '${overview.referrals.qualifiedReferrals} Qualified (${overview.referrals.qualificationRate.toStringAsFixed(0)}%)',
        badgeColor: const Color(0xFFECFDF5),
        badgeTextColor: const Color(0xFF065F46),
        icon: Icons.people_alt_outlined,
        iconColor: AppColors.primaryNew,
      ),
      _buildUnifiedMetricCard(
        title: 'Gross Transactions',
        value: _currencyFmt.format(report.grossTransactionVolume),
        badge: 'Jobs Volume',
        badgeColor: const Color(0xFFEEF2FF),
        badgeTextColor: const Color(0xFF4338CA),
        icon: Icons.work_outline_rounded,
        iconColor: const Color(0xFF6366F1),
      ),
      _buildUnifiedMetricCard(
        title: 'Platform Earnings',
        value: _currencyFmt.format(report.grossPlatformFee),
        badge: 'Commission Fee',
        badgeColor: const Color(0xFFECFDF5),
        badgeTextColor: const Color(0xFF065F46),
        icon: Icons.trending_up_rounded,
        iconColor: const Color(0xFF10B981),
        valueColor: const Color(0xFF047857),
      ),
      _buildUnifiedMetricCard(
        title: 'Bonuses Paid',
        value: _currencyFmt.format(report.withdrawalsPaid),
        badge: '${overview.withdrawalsPaid.count} Payouts Processed',
        badgeColor: const Color(0xFFFEF2F2),
        badgeTextColor: const Color(0xFF991B1B),
        icon: Icons.payments_outlined,
        iconColor: const Color(0xFFEF4444),
        valueColor: const Color(0xFFB91C1C),
      ),
      _buildUnifiedMetricCard(
        title: 'Net Program Revenue',
        value: _currencyFmt.format(report.netPlatformRevenue),
        badge: isNegativeProfit ? 'Growth Investment' : 'Net Profit',
        badgeColor: isNegativeProfit
            ? const Color(0xFFFEE2E2)
            : const Color(0xFFD1FAE5),
        badgeTextColor: isNegativeProfit
            ? const Color(0xFF991B1B)
            : const Color(0xFF065F46),
        icon: Icons.account_balance_wallet_outlined,
        iconColor: isNegativeProfit
            ? const Color(0xFFEF4444)
            : const Color(0xFF10B981),
        valueColor: isNegativeProfit
            ? const Color(0xFFDC2626)
            : const Color(0xFF059669),
      ),
      _buildUnifiedMetricCard(
        title: 'Anti-Fraud Health',
        value:
            '${overview.openFraudFlags} Flags • ${overview.openDisputes} Disputes',
        badge: overview.openFraudFlags == 0 ? 'All Clear' : 'Attention Needed',
        badgeColor: overview.openFraudFlags == 0
            ? const Color(0xFFECFDF5)
            : const Color(0xFFFEF2F2),
        badgeTextColor: overview.openFraudFlags == 0
            ? const Color(0xFF065F46)
            : const Color(0xFF991B1B),
        icon: Icons.shield_outlined,
        iconColor: overview.openFraudFlags == 0
            ? AppColors.success
            : AppColors.error,
        valueFontSize: 16.0,
      ),
      _buildUnifiedMetricCard(
        title: 'Unclaimed Rewards',
        value: _currencyFmt.format(report.availableRewardLiability),
        badge: 'In User Wallets',
        badgeColor: const Color(0xFFFEF3C7),
        badgeTextColor: const Color(0xFF92400E),
        icon: Icons.savings_outlined,
        iconColor: const Color(0xFFF59E0B),
      ),
      _buildUnifiedMetricCard(
        title: 'Reversed Rewards',
        value: _currencyFmt.format(report.rewardsReversed),
        badge: 'Saved / Revoked',
        badgeColor: const Color(0xFFFEE2E2),
        badgeTextColor: const Color(0xFF991B1B),
        icon: Icons.replay_rounded,
        iconColor: const Color(0xFFEF4444),
        valueColor: const Color(0xFFDC2626),
      ),
      _buildUnifiedMetricCard(
        title: 'Cashback Redeemed',
        value: _currencyFmt.format(overview.cashbackRedeemed.amount),
        badge: '${overview.cashbackRedeemed.count} Cashback Redeemed',
        badgeColor: const Color(0xFFF5F3FF),
        badgeTextColor: const Color(0xFF6D28D9),
        icon: Icons.redeem_rounded,
        iconColor: const Color(0xFF7C3AED),
        valueColor: const Color(0xFF6D28D9),
      ),
    ];

    if (isDesktop) {
      const int itemsPerRow = 4;
      final List<Widget> rows = [];

      for (int i = 0; i < cards.length; i += itemsPerRow) {
        final end = (i + itemsPerRow < cards.length)
            ? i + itemsPerRow
            : cards.length;
        final rowCards = cards.sublist(i, end);

        if (rows.isNotEmpty) {
          rows.add(const SizedBox(height: 16));
        }

        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...rowCards.asMap().entries.map(
                  (entry) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: (entry.key < itemsPerRow - 1) ? 16 : 0,
                      ),
                      child: entry.value,
                    ),
                  ),
                ),
                // Fill empty slots so all cards in any row keep the exact same width
                for (int j = rowCards.length; j < itemsPerRow; j++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: j < itemsPerRow - 1 ? 16 : 0,
                      ),
                      child: const SizedBox.shrink(),
                    ),
                  ),
              ],
            ),
          ),
        );
      }

      return Column(children: rows);
    } else if (isTablet) {
      return Column(
        children: [
          for (int i = 0; i < cards.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cards[i]),
                  const SizedBox(width: 16),
                  if (i + 1 < cards.length)
                    Expanded(child: cards[i + 1])
                  else
                    const Expanded(child: SizedBox.shrink()),
                ],
              ),
            ),
          ],
        ],
      );
    } else {
      return Column(
        children: cards
            .map(
              (card) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: card,
              ),
            )
            .toList(),
      );
    }
  }

  Widget _buildUnifiedMetricCard({
    required String title,
    required String value,
    required String badge,
    required Color badgeColor,
    required Color badgeTextColor,
    required IconData icon,
    required Color iconColor,
    Color? valueColor,
    double valueFontSize = 20,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: valueFontSize,
              fontWeight: FontWeight.bold,
              color: valueColor ?? const Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badge,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: badgeTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFunnelCard(ReferralOverviewModel overview) {
    final refs = overview.referrals;
    final total = refs.totalReferrals > 0 ? refs.totalReferrals : 1;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryNew.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.filter_alt_outlined,
                  color: AppColors.primaryNew,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Referral Conversion Funnel',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                    Text(
                      'Progression from referral link clicks to qualified milestone',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFF3F4F6), height: 1),
          const SizedBox(height: 18),

          _buildFunnelRow(
            label: 'Total Referral Invites',
            count: refs.totalReferrals,
            percentage: 1.0,
            barColor: const Color(0xFF6366F1),
          ),
          const SizedBox(height: 14),
          _buildFunnelRow(
            label: 'Account Registered',
            count: refs.registeredReferrals,
            percentage: refs.registeredReferrals / total,
            barColor: AppColors.primaryNew,
          ),
          const SizedBox(height: 14),
          _buildFunnelRow(
            label: 'Milestone Qualified (Reward Earned)',
            count: refs.qualifiedReferrals,
            percentage: refs.qualifiedReferrals / total,
            barColor: const Color(0xFF10B981),
            isHighlighted: true,
          ),
          const SizedBox(height: 14),
          _buildFunnelRow(
            label: 'Ineligible / Rejected',
            count: refs.rejectedReferrals,
            percentage: refs.rejectedReferrals / total,
            barColor: const Color(0xFF94A3B8),
          ),
          const SizedBox(height: 14),
          _buildFunnelRow(
            label: 'Fraud Flagged',
            count: refs.fraudFlaggedReferrals,
            percentage: refs.fraudFlaggedReferrals / total,
            barColor: AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _buildFunnelRow({
    required String label,
    required int count,
    required double percentage,
    required Color barColor,
    bool isHighlighted = false,
  }) {
    final pctString = '${(percentage * 100).toStringAsFixed(1)}%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.w500,
                color: isHighlighted
                    ? const Color(0xFF111827)
                    : const Color(0xFF4B5563),
              ),
            ),
            Row(
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: barColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    pctString,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: barColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percentage.clamp(0.0, 1.0),
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildRewardsLiabilityCard(ReferralOverviewModel overview) {
    final status = overview.rewardsByStatus;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryNew.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.account_balance_outlined,
                  color: AppColors.primaryNew,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rewards By Status',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                    Text(
                      'Outstanding reward obligations categorized by lifecycle state',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFF3F4F6), height: 1),
          const SizedBox(height: 16),

          _buildRewardStatusTile(
            title: 'Available for Payout / Use',
            count: status.available.count,
            amount: status.available.amount,
            description:
                'Matured rewards ready for provider withdrawal or seeker checkout',
            badge: 'AVAILABLE',
            color: const Color(0xFF10B981),
          ),
          const SizedBox(height: 12),
          _buildRewardStatusTile(
            title: 'On-Hold (Fraud Lock Period)',
            count: status.onHold.count,
            amount: status.onHold.amount,
            description:
                'Subject to verification holding days before moving to Available',
            badge: 'ON HOLD',
            color: const Color(0xFFF59E0B),
          ),
          const SizedBox(height: 12),
          _buildRewardStatusTile(
            title: 'Reversed / Revoked',
            count: status.reversed.count,
            amount: status.reversed.amount,
            description:
                'Clawed back due to task dispute, cancellation, or fraud',
            badge: 'REVERSED',
            color: const Color(0xFF64748B),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardStatusTile({
    required String title,
    required int count,
    required double amount,
    required String description,
    required String badge,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$count reward${count == 1 ? '' : 's'}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
              Text(
                _currencyFmt.format(amount),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(String error) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            const Text(
              'Failed to load referral analytics',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Retry',
              isOutlined: true,
              prefixIcon: Icons.refresh_rounded,
              onPressed: () {
                ref
                    .read(adminReferralOverviewViewModelProvider.notifier)
                    .loadAnalytics();
              },
              height: 38,
              width: 120,
            ),
          ],
        ),
      ),
    );
  }
}
