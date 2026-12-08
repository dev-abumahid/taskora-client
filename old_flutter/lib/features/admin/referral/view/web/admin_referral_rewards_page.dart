import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/date_picker_utils.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_reward_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/wallet_adjustment_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/dialog/admin_wallet_adjustment_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/dialog/reward_detail_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/viewmodel/admin_referral_rewards_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class AdminReferralRewardsPage extends ConsumerStatefulWidget {
  const AdminReferralRewardsPage({super.key});

  @override
  ConsumerState<AdminReferralRewardsPage> createState() =>
      _AdminReferralRewardsPageState();
}

class _AdminReferralRewardsPageState
    extends ConsumerState<AdminReferralRewardsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  final NumberFormat _currencyFmt = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );
  final DateFormat _dateFmt = DateFormat('dd MMM yyyy');

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange(
    BuildContext context,
    AdminReferralRewardsState state,
  ) async {
    final picked = await showWebDateRangePicker(
      context: context,
      initialDateRange: state.fromDate != null && state.toDate != null
          ? DateTimeRange(start: state.fromDate!, end: state.toDate!)
          : null,
    );

    if (picked != null) {
      ref
          .read(adminReferralRewardsViewModelProvider.notifier)
          .setDateRange(picked.start, picked.end);
    }
  }

  String _formatRewardType(String type) {
    switch (type) {
      case 'provider_registration_reward':
        return 'Provider Registration';
      case 'provider_referral_reward':
        return 'Provider Referral';
      case 'seeker_first_task_cashback':
        return 'Seeker Task Cashback';
      case 'seeker_referral_cashback':
        return 'Seeker Referral';
      default:
        return type.replaceAll('_', ' ');
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return const Color(0xFF10B981);
      case 'on_hold':
        return const Color(0xFFF59E0B);
      case 'pending':
        return const Color(0xFF3B82F6);
      case 'reversed':
      case 'cancelled':
      case 'rejected':
        return const Color(0xFFEF4444);
      case 'redeemed':
      case 'withdrawn':
        return const Color(0xFF8B5CF6);
      default:
        return const Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminReferralRewardsViewModelProvider);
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
            // Page Header
            _buildPageHeader(),
            const SizedBox(height: AppDimens.lg),

            // Top Quick Filter Toolbar
            _buildFilterToolbar(context, state),
            const SizedBox(height: AppDimens.md),

            // Main Data Table Card
            _buildTableCard(context, state),
          ],
        ),
      ),
    );
  }

  Widget _buildPageHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageBar(title: 'Referral Rewards'),
      ],
    );
  }

  Future<void> _openWalletAdjustmentDialog({
    WalletAdjustableUser? preselectedUser,
    String? initialRole,
  }) async {
    final result = await showAdminWalletAdjustmentDialog(
      context: context,
      preselectedUser: preselectedUser,
      initialRole: initialRole,
    );
    if (result == true) {
      ref.read(adminReferralRewardsViewModelProvider.notifier).loadRewards();
    }
  }

  Widget _buildFilterToolbar(
    BuildContext context,
    AdminReferralRewardsState state,
  ) {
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
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Search Field
              SizedBox(
                width: 260,
                height: 38,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (val) {
                    ref
                        .read(adminReferralRewardsViewModelProvider.notifier)
                        .setSearchQuery(val);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search user email, ref code...',
                    hintStyle: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF9CA3AF),
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 18,
                      color: Color(0xFF9CA3AF),
                    ),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16),
                            onPressed: () {
                              _searchCtrl.clear();
                              ref
                                  .read(
                                    adminReferralRewardsViewModelProvider
                                        .notifier,
                                  )
                                  .setSearchQuery('');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.primaryNew),
                    ),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
              ),

              // Program Dropdown
              _buildDropdownFilter(
                label: 'Program',
                value: state.selectedProgram ?? '--',
                items: const [
                  DropdownMenuItem(value: '--', child: Text('All Programs')),
                  DropdownMenuItem(value: 'provider', child: Text('Provider')),
                  DropdownMenuItem(value: 'seeker', child: Text('Seeker')),
                ],
                onChanged: (val) {
                  ref
                      .read(adminReferralRewardsViewModelProvider.notifier)
                      .setProgram(val);
                },
              ),

              // Status Dropdown
              _buildDropdownFilter(
                label: 'Status',
                value: state.selectedStatus ?? '--',
                items: const [
                  DropdownMenuItem(value: '--', child: Text('All Statuses')),
                  DropdownMenuItem(
                    value: 'available',
                    child: Text('Available'),
                  ),
                  DropdownMenuItem(value: 'on_hold', child: Text('On Hold')),
                  DropdownMenuItem(value: 'pending', child: Text('Pending')),
                  DropdownMenuItem(value: 'redeemed', child: Text('Redeemed')),
                  DropdownMenuItem(
                    value: 'withdrawn',
                    child: Text('Withdrawn'),
                  ),
                  DropdownMenuItem(value: 'reversed', child: Text('Reversed')),
                  DropdownMenuItem(
                    value: 'cancelled',
                    child: Text('Cancelled'),
                  ),
                  DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
                ],
                onChanged: (val) {
                  ref
                      .read(adminReferralRewardsViewModelProvider.notifier)
                      .setStatus(val);
                },
              ),

              // Reward Type Dropdown
              _buildDropdownFilter(
                label: 'Reward Type',
                value: state.selectedRewardType ?? '--',
                items: const [
                  DropdownMenuItem(
                    value: '--',
                    child: Text('All Reward Types'),
                  ),
                  DropdownMenuItem(
                    value: 'provider_registration_reward',
                    child: Text('Provider Registration'),
                  ),
                  DropdownMenuItem(
                    value: 'provider_referral_reward',
                    child: Text('Provider Referral'),
                  ),
                  DropdownMenuItem(
                    value: 'seeker_first_task_cashback',
                    child: Text('Seeker Task Cashback'),
                  ),
                  DropdownMenuItem(
                    value: 'seeker_referral_cashback',
                    child: Text('Seeker Referral Cashback'),
                  ),
                ],
                onChanged: (val) {
                  ref
                      .read(adminReferralRewardsViewModelProvider.notifier)
                      .setRewardType(val);
                },
              ),

              // Date Range Button
              InkWell(
                onTap: () => _pickDateRange(context, state),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: state.fromDate != null
                        ? AppColors.primaryNew.withValues(alpha: 0.05)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: state.fromDate != null
                          ? AppColors.primaryNew
                          : const Color(0xFFE5E7EB),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 15,
                        color: state.fromDate != null
                            ? AppColors.primaryNew
                            : const Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        state.fromDate != null && state.toDate != null
                            ? '${_dateFmt.format(state.fromDate!)} - ${_dateFmt.format(state.toDate!)}'
                            : 'Filter Date',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: state.fromDate != null
                              ? AppColors.primaryNew
                              : const Color(0xFF374151),
                        ),
                      ),
                      if (state.fromDate != null) ...[
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            ref
                                .read(
                                  adminReferralRewardsViewModelProvider
                                      .notifier,
                                )
                                .setDateRange(null, null);
                          },
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: AppColors.primaryNew,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Clear All Filters
              if (state.hasActiveFilters)
                TextButton.icon(
                  onPressed: () {
                    _searchCtrl.clear();
                    ref
                        .read(adminReferralRewardsViewModelProvider.notifier)
                        .clearFilters();
                  },
                  icon: const Icon(
                    Icons.filter_alt_off_outlined,
                    size: 16,
                    color: AppColors.error,
                  ),
                  label: const Text(
                    'Reset',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    final isSelected = value != '--';

    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primaryNew.withValues(alpha: 0.05)
            : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? AppColors.primaryNew : const Color(0xFFE5E7EB),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          items: items,
          onChanged: onChanged,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: Color(0xFF6B7280),
          ),
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.primaryNew : const Color(0xFF374151),
          ),
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildTableCard(
    BuildContext context,
    AdminReferralRewardsState state,
  ) {
    final items = state.filteredItems;

    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Table Header Info Strip
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text(
                      'All Rewards Ledger',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${state.total} Total',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryNew,
                        ),
                      ),
                    ),
                  ],
                ),
                if (state.isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryNew,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          // Table Content
          if (state.isLoading && items.isEmpty)
            _buildLoadingState()
          else if (state.error != null && items.isEmpty)
            _buildErrorState(state.error!)
          else if (items.isEmpty)
            _buildEmptyState(state)
          else
            _buildDataTable(items),

          // Pagination Bar
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          _buildPaginationBar(state),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      height: 320,
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryNew),
          ),
          SizedBox(height: 14),
          Text(
            'Fetching referral rewards...',
            style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Container(
      height: 320,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 40,
            color: AppColors.error,
          ),
          const SizedBox(height: 12),
          const Text(
            'Failed to load rewards',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Retry',
            isOutlined: true,
            prefixIcon: Icons.refresh_rounded,
            onPressed: () {
              ref
                  .read(adminReferralRewardsViewModelProvider.notifier)
                  .loadRewards();
            },
            height: 36,
            width: 100,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AdminReferralRewardsState state) {
    return Container(
      height: 280,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(26),
            ),
            child: const Icon(
              Icons.inbox_outlined,
              size: 26,
              color: Color(0xFF9CA3AF),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'No referral rewards found',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'No reward records matched your active filter criteria.',
            style: TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
          ),
          if (state.hasActiveFilters) ...[
            const SizedBox(height: 14),
            PrimaryButton(
              label: 'Clear Filters',
              isOutlined: true,
              onPressed: () {
                _searchCtrl.clear();
                ref
                    .read(adminReferralRewardsViewModelProvider.notifier)
                    .clearFilters();
              },
              height: 34,
              width: 120,
              fontSize: 12,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDataTable(List<AdminReferralRewardItemModel> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth > 950 ? constraints.maxWidth : 950,
            ),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
              headingTextStyle: const TextStyle(
                color: Color(0xFF4B5563),
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
              dataRowMinHeight: 62,
              dataRowMaxHeight: 62,
              dataRowColor: WidgetStateProperty.resolveWith<Color?>((states) {
                if (states.contains(WidgetState.hovered)) {
                  return const Color(0xFFF8FAFC);
                }
                return null;
              }),
              horizontalMargin: 20,
              columnSpacing: 24,
              columns: const [
                DataColumn(label: Text('RECIPIENT')),
                DataColumn(label: Text('PROGRAM & TYPE')),
                DataColumn(label: Text('AMOUNT')),
                DataColumn(label: Text('VESTING / HOLD')),
                DataColumn(label: Text('STATUS')),
                DataColumn(label: Text('CREATED AT')),
                DataColumn(label: Center(child: Text('ACTION'))),
              ],
              rows: items.map((item) {
                final user = item.user;
                final statusColor = _getStatusColor(item.status);
                final isProvider = item.program == 'provider';

                return DataRow(
                  cells: [
                    // 1. Recipient
                    DataCell(
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              user?.email ?? 'Unknown User',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isProvider
                                        ? const Color(0xFFEFF6FF)
                                        : const Color(0xFFFAF5FF),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                  child: Text(
                                    user?.role.toUpperCase() ??
                                        item.program.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: isProvider
                                          ? const Color(0xFF1D4ED8)
                                          : const Color(0xFF7E22CE),
                                    ),
                                  ),
                                ),
                                if (user?.referralCode != null) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    'Code: ${user!.referralCode!}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF6B7280),
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 2. Program & Type
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _formatRewardType(item.rewardType),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isProvider ? 'Provider Program' : 'Seeker Program',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 3. Amount
                    DataCell(
                      Text(
                        _currencyFmt.format(item.amount),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),

                    // 4. Vesting / Hold
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.holdingPeriodDays > 0
                                ? '${item.holdingPeriodDays}d hold'
                                : 'No hold',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF374151),
                            ),
                          ),
                          if (item.availableAt != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Avail: ${_formatDate(item.availableAt!)}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // 5. Status Badge
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.status.replaceAll('_', ' ').toUpperCase(),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ),

                    // 6. Created Date
                    DataCell(
                      Text(
                        _formatDate(item.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),

                    // 7. Action: Eye Icon & 3-dots Menu
                    DataCell(_buildActionCell(context, item)),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionCell(
    BuildContext context,
    AdminReferralRewardItemModel item,
  ) {
    final status = item.status.toLowerCase();
    final isPending = status == 'pending';
    final isOnHold = status == 'on_hold';
    final hasActions = isPending || isOnHold;
    final hasMenu = hasActions || item.user != null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // View Details Button
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            hoverColor: AppColors.primaryNew.withValues(alpha: 0.1),
            onTap: () {
              showRewardDetailDialog(context: context, rewardId: item.id);
            },
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.primaryNew.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Tooltip(
                message: 'View Details',
                child: Icon(
                  Icons.visibility_outlined,
                  size: 16,
                  color: AppColors.primaryNew,
                ),
              ),
            ),
          ),
        ),
        if (hasMenu) ...[
          const SizedBox(width: 6),
          Theme(
            data: Theme.of(context).copyWith(
              popupMenuTheme: PopupMenuThemeData(
                color: Colors.white,
                elevation: 6,
                shadowColor: Colors.black.withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
              ),
            ),
            child: PopupMenuButton<String>(
              tooltip: 'More actions',
              offset: const Offset(-20, 36),
              onSelected: (val) {
                if (val == 'adjust_wallet') {
                  final u = item.user;
                  _openWalletAdjustmentDialog(
                    preselectedUser: u != null
                        ? WalletAdjustableUser(
                            id: u.id,
                            name: u.email.split('@').first,
                            email: u.email,
                            role: u.role.toLowerCase(),
                            status: 'active',
                          )
                        : null,
                    initialRole: item.program,
                  );
                } else {
                  _handleAction(context, item: item, action: val);
                }
              },
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: const Icon(
                  Icons.more_vert_rounded,
                  size: 16,
                  color: Color(0xFF4B5563),
                ),
              ),
              itemBuilder: (ctx) {
                return [
                  if (hasActions) ...[
                    // Approve
                    PopupMenuItem<String>(
                      value: 'approve',
                      height: 40,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: Color(0xFF059669),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Approve Reward',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Hold (only if pending)
                    if (isPending)
                      PopupMenuItem<String>(
                        value: 'hold',
                        height: 40,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: const Icon(
                                Icons.pause_circle_rounded,
                                size: 14,
                                color: Color(0xFFD97706),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'Place on Hold',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const PopupMenuDivider(height: 1),
                    // Reject
                    PopupMenuItem<String>(
                      value: 'reject',
                      height: 40,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Icon(
                              Icons.cancel_rounded,
                              size: 14,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Reject Reward',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  // Manual Wallet Adjustment Option
                  if (item.user != null) ...[
                    if (hasActions) const PopupMenuDivider(height: 1),
                    PopupMenuItem<String>(
                      value: 'adjust_wallet',
                      height: 40,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryNew.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              size: 14,
                              color: AppColors.primaryNew,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Adjust User Wallet',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ];
              },
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _handleAction(
    BuildContext context, {
    required AdminReferralRewardItemModel item,
    required String action,
  }) async {
    final reasonCtrl = TextEditingController(
      text: action == 'approve' ? 'Approved by admin' : '',
    );
    final formKey = GlobalKey<FormState>();

    String title;
    String subtitle;
    String submitLabel;
    Color actionColor;
    Color softBgColor;
    Color borderColor;
    IconData icon;
    String description;
    String hintText;

    switch (action) {
      case 'approve':
        title = 'Approve Reward';
        subtitle = 'Qualify and approve this referral reward for payout';
        submitLabel = 'Approve Reward';
        actionColor = const Color(0xFF059669);
        softBgColor = const Color(0xFFECFDF5);
        borderColor = const Color(0xFFA7F3D0);
        icon = Icons.check_circle_rounded;
        description =
            'Approving will immediately transition this reward out of holding/review status and make it available for user payout or wallet credit.';
        hintText = 'Optional approval note (e.g., Task completion verified)';
        break;
      case 'hold':
        title = 'Place Reward on Hold';
        subtitle = 'Suspend reward payout for manual investigation';
        submitLabel = 'Place on Hold';
        actionColor = const Color(0xFFD97706);
        softBgColor = const Color(0xFFFFFBEB);
        borderColor = const Color(0xFFFDE68A);
        icon = Icons.pause_circle_rounded;
        description =
            'Putting this reward on hold temporarily pauses disbursement. Provide a clear reason for the audit trail.';
        hintText = 'e.g., Manual security review, suspicious activity check';
        break;
      case 'reject':
      default:
        title = 'Reject Reward';
        subtitle = 'Permanently disqualify this referral reward';
        submitLabel = 'Reject Reward';
        actionColor = const Color(0xFFDC2626);
        softBgColor = const Color(0xFFFEF2F2);
        borderColor = const Color(0xFFFECACA);
        icon = Icons.cancel_rounded;
        description =
            'This action is irreversible. The reward will be marked as rejected and funds will not be disbursed to the recipient.';
        hintText = 'e.g., Self-referral detected, failed eligibility criteria';
        break;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        bool isSubmitting = false;
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 20, 16, 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: softBgColor,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: borderColor),
                              ),
                              child: Icon(icon, color: actionColor, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    subtitle,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () => Navigator.of(ctx).pop(false),
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 20,
                                color: Color(0xFF9CA3AF),
                              ),
                              hoverColor: const Color(0xFFF3F4F6),
                              splashRadius: 18,
                              tooltip: 'Close',
                            ),
                          ],
                        ),
                      ),

                      const Divider(height: 1, color: Color(0xFFE5E7EB)),

                      // 2. Body
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                          child: Form(
                            key: formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Reward Context Card
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9FAFB),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: const Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Text(
                                                'Reward Amount: ',
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: Color(0xFF6B7280),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              Text(
                                                '${_currencyFmt.format(item.amount)} ${item.currency}',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF111827),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEFF6FF),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: const Color(0xFFBFDBFE),
                                              ),
                                            ),
                                            child: Text(
                                              item.program.toUpperCase(),
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF1D4ED8),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.person_outline_rounded,
                                            size: 15,
                                            color: Color(0xFF6B7280),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              item.user?.email ??
                                                  'Unknown User',
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w500,
                                                color: Color(0xFF374151),
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // Info Notice
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: softBgColor.withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: borderColor.withValues(alpha: 0.6),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        action == 'approve'
                                            ? Icons.info_outline_rounded
                                            : Icons.warning_amber_rounded,
                                        size: 16,
                                        color: actionColor,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          description,
                                          style: TextStyle(
                                            fontSize: 12,
                                            height: 1.4,
                                            color:
                                                actionColor ==
                                                    const Color(0xFF059669)
                                                ? const Color(0xFF065F46)
                                                : actionColor ==
                                                      const Color(0xFFD97706)
                                                ? const Color(0xFF92400E)
                                                : const Color(0xFF991B1B),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // Input Reason Label
                                Row(
                                  children: [
                                    Text(
                                      action == 'approve'
                                          ? 'Audit Note / Reason'
                                          : 'Reason for Action',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF374151),
                                      ),
                                    ),
                                    if (action != 'approve') ...[
                                      const SizedBox(width: 3),
                                      const Text(
                                        '*',
                                        style: TextStyle(
                                          color: Color(0xFFDC2626),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ] else ...[
                                      const SizedBox(width: 4),
                                      const Text(
                                        '(Optional)',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: Color(0xFF9CA3AF),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: reasonCtrl,
                                  maxLines: 2,
                                  validator: (val) {
                                    if (action != 'approve' &&
                                        (val == null || val.trim().isEmpty)) {
                                      return 'Please provide a reason to continue';
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    hintText: hintText,
                                    hintStyle: const TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF9CA3AF),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: const EdgeInsets.all(12),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFD1D5DB),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFD1D5DB),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                        color: actionColor,
                                        width: 1.5,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFEF4444),
                                      ),
                                    ),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // 3. Web Modal Footer Actions Bar
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 14,
                        ),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                          border: Border(
                            top: BorderSide(color: Color(0xFFE5E7EB)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Cancel button
                            PrimaryButton(
                              label: 'Cancel',
                              isOutlined: true,
                              width: null,
                              height: 38,
                              textColor: const Color(0xFF374151),
                              borderSide: const BorderSide(
                                color: Color(0xFFD1D5DB),
                              ),
                              borderRadius: BorderRadius.circular(8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              onPressed: isSubmitting
                                  ? null
                                  : () => Navigator.of(ctx).pop(false),
                            ),
                            const SizedBox(width: 12),
                            // Confirm Submit Button
                            PrimaryButton(
                              label: submitLabel,
                              width: null,
                              height: 38,
                              color: actionColor,
                              textColor: Colors.white,
                              prefixIcon: icon,
                              isLoading: isSubmitting,
                              borderRadius: BorderRadius.circular(8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              onPressed: isSubmitting
                                  ? null
                                  : () async {
                                      if (!formKey.currentState!.validate()) {
                                        return;
                                      }
                                      setDialogState(() => isSubmitting = true);
                                      try {
                                        final notifier = ref.read(
                                          adminReferralRewardsViewModelProvider
                                              .notifier,
                                        );
                                        if (action == 'approve') {
                                          await notifier.approveReward(
                                            item.id,
                                            reason: reasonCtrl.text.trim(),
                                          );
                                        } else if (action == 'hold') {
                                          await notifier.holdReward(
                                            item.id,
                                            reason: reasonCtrl.text.trim(),
                                          );
                                        } else if (action == 'reject') {
                                          await notifier.rejectReward(
                                            item.id,
                                            reason: reasonCtrl.text.trim(),
                                          );
                                        }
                                        if (ctx.mounted) {
                                          Navigator.of(ctx).pop(true);
                                        }
                                      } catch (e) {
                                        setDialogState(
                                          () => isSubmitting = false,
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Action failed: $e',
                                              ),
                                              backgroundColor: AppColors.error,
                                            ),
                                          );
                                        }
                                      }
                                    },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (confirmed == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            action == 'approve'
                ? 'Reward approved successfully'
                : action == 'hold'
                ? 'Reward placed on hold successfully'
                : 'Reward rejected successfully',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildPaginationBar(AdminReferralRewardsState state) {
    final startIdx = state.total == 0 ? 0 : (state.page - 1) * state.limit + 1;
    final endIdx = (state.page * state.limit) > state.total
        ? state.total
        : state.page * state.limit;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Items Range Text
          Text(
            state.total > 0
                ? 'Showing $startIdx to $endIdx of ${state.total} rewards'
                : 'No rewards to display',
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
          ),

          // Pagination Controls
          Row(
            children: [
              // Page size selector
              Row(
                children: [
                  const Text(
                    'Per page: ',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: state.limit,
                      items: const [
                        DropdownMenuItem(value: 10, child: Text('10')),
                        DropdownMenuItem(value: 20, child: Text('20')),
                        DropdownMenuItem(value: 50, child: Text('50')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          ref
                              .read(
                                adminReferralRewardsViewModelProvider.notifier,
                              )
                              .setLimit(val);
                        }
                      },
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),

              // Previous Page
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed: state.page > 1
                    ? () => ref
                          .read(adminReferralRewardsViewModelProvider.notifier)
                          .setPage(state.page - 1)
                    : null,
                splashRadius: 16,
              ),

              // Page counter
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryNew.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${state.page} / ${state.totalPages > 0 ? state.totalPages : 1}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryNew,
                  ),
                ),
              ),

              // Next Page
              IconButton(
                icon: const Icon(Icons.chevron_right, size: 20),
                onPressed: state.page < state.totalPages
                    ? () => ref
                          .read(adminReferralRewardsViewModelProvider.notifier)
                          .setPage(state.page + 1)
                    : null,
                splashRadius: 16,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return _dateFmt.format(dt);
    } catch (_) {
      return iso;
    }
  }
}
