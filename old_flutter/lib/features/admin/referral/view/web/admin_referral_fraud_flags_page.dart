import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_fraud_flag_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/dialog/fraud_flag_detail_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/dialog/fraud_flag_review_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/viewmodel/admin_referral_fraud_flags_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';

class AdminReferralFraudFlagsPage extends ConsumerStatefulWidget {
  const AdminReferralFraudFlagsPage({super.key});

  @override
  ConsumerState<AdminReferralFraudFlagsPage> createState() =>
      _AdminReferralFraudFlagsPageState();
}

class _AdminReferralFraudFlagsPageState
    extends ConsumerState<AdminReferralFraudFlagsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  final DateFormat _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminReferralFraudFlagsViewModelProvider);
    final isMobile = LayoutUtils.isMobile(context);
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final horizontalPadding = isMobile
        ? 16.0
        : (isMobileOrTablet ? 24.0 : 32.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Column(
          children: [
            // const PageBar(title: 'Referral Fraud Flags'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Page Header
                        _buildHeader(context, state),
                        const SizedBox(height: 18),

                        // Filter Toolbar
                        _buildFilterBar(context, state),
                        const SizedBox(height: 18),

                        // Fraud Flags Table
                        _buildTableCard(context, state),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AdminReferralFraudFlagsState state,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Referral Fraud & Risk Detection',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                      letterSpacing: -0.3,
                    ),
                  ),
                  // const SizedBox(width: 10),
                  // Container(
                  //   padding: const EdgeInsets.symmetric(
                  //     horizontal: 8,
                  //     vertical: 2,
                  //   ),
                  //   decoration: BoxDecoration(
                  //     color: const Color(0xFFFEF2F2),
                  //     borderRadius: BorderRadius.circular(12),
                  //     border: Border.all(color: const Color(0xFFFECACA)),
                  //   ),
                  //   child: Text(
                  //     '${state.total} Flags Detected',
                  //     style: const TextStyle(
                  //       fontSize: 11,
                  //       fontWeight: FontWeight.bold,
                  //       color: Color(0xFFDC2626),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              // const SizedBox(height: 4),
              // const Text(
              //   'Audit flagged referral claims, duplicate identity collisions, shared devices, and clear or confirm fraud holds.',
              //   style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              // ),
            ],
          ),
        ),
        // Refresh Button
        OutlinedButton.icon(
          onPressed: state.isLoading
              ? null
              : () => ref
                    .read(adminReferralFraudFlagsViewModelProvider.notifier)
                    .loadFraudFlags(),
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('Refresh'),
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF374151),
            side: const BorderSide(color: Color(0xFFD1D5DB)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar(
    BuildContext context,
    AdminReferralFraudFlagsState state,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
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
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          // Left: Search Field
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320, minWidth: 220),
            child: SizedBox(
              height: 38,
              child: TextField(
                controller: _searchCtrl,
                onChanged: (val) {
                  ref
                      .read(adminReferralFraudFlagsViewModelProvider.notifier)
                      .setSearchQuery(val);
                },
                decoration: InputDecoration(
                  hintText: 'Search user email, ref code, rule...',
                  hintStyle: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF9CA3AF),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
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
                                  adminReferralFraudFlagsViewModelProvider
                                      .notifier,
                                )
                                .setSearchQuery('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF9FAFB),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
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
          ),

          // Right: Status Dropdown, Risk Level Dropdown, Reset
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Status Dropdown
              _buildDropdownFilter(
                label: 'Status',
                value: state.statusFilter,
                items: const [
                  DropdownMenuItem(value: '--', child: Text('All Statuses')),
                  DropdownMenuItem(
                    value: 'open',
                    child: Text('Open / Pending'),
                  ),
                  DropdownMenuItem(value: 'cleared', child: Text('Cleared')),
                  DropdownMenuItem(
                    value: 'confirmed',
                    child: Text('Confirmed Fraud'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    ref
                        .read(adminReferralFraudFlagsViewModelProvider.notifier)
                        .setStatusFilter(val);
                  }
                },
              ),

              // Risk Level Dropdown
              _buildDropdownFilter(
                label: 'Risk Level',
                value: state.riskLevelFilter,
                items: const [
                  DropdownMenuItem(value: '--', child: Text('All Risk Levels')),
                  DropdownMenuItem(value: 'low', child: Text('Low Risk')),
                  DropdownMenuItem(value: 'medium', child: Text('Medium Risk')),
                  DropdownMenuItem(value: 'high', child: Text('High Risk')),
                  DropdownMenuItem(
                    value: 'critical',
                    child: Text('Critical Risk'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    ref
                        .read(adminReferralFraudFlagsViewModelProvider.notifier)
                        .setRiskLevelFilter(val);
                  }
                },
              ),

              // Reset Filters
              if (state.statusFilter != '--' ||
                  state.riskLevelFilter != '--' ||
                  state.searchQuery.isNotEmpty)
                TextButton.icon(
                  onPressed: () {
                    _searchCtrl.clear();
                    ref
                        .read(adminReferralFraudFlagsViewModelProvider.notifier)
                        .resetFilters();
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
    AdminReferralFraudFlagsState state,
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
          // Padding(
          //   padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //     children: [
          //       Row(
          //         children: [
          // const Text(
          //   'Fraud Flag Audit Ledger',
          //   style: TextStyle(
          //     fontSize: 15,
          //     fontWeight: FontWeight.w600,
          //     color: Color(0xFF111827),
          //   ),
          // ),
          // const SizedBox(width: 8),
          // Container(
          //   padding: const EdgeInsets.symmetric(
          //     horizontal: 8,
          //     vertical: 2,
          //   ),
          //   decoration: BoxDecoration(
          //     color: const Color(0xFFFEF2F2),
          //     borderRadius: BorderRadius.circular(12),
          //   ),
          //   child: Text(
          //     '${state.total} Total',
          //     style: const TextStyle(
          //       fontSize: 11,
          //       fontWeight: FontWeight.bold,
          //       color: Color(0xFFDC2626),
          //     ),
          //   ),
          // ),
          //         ],
          //       ),
          //       if (state.isLoading)
          //         const SizedBox(
          //           width: 16,
          //           height: 16,
          //           child: CircularProgressIndicator(strokeWidth: 2),
          //         ),
          //     ],
          //   ),
          // ),

          const Divider(height: 1, color: Color(0xFFE5E7EB)),

          // Table Content
          if (state.isLoading && items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 60),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3F4F6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified_outlined,
                        size: 26,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No fraud flags found',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'All referral transactions are clean and compliant with current filter criteria.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: const Color(0xFFF3F4F6)),
                child: DataTable(
                  horizontalMargin: 18,
                  columnSpacing: 20,
                  headingRowHeight: 44,
                  dataRowMinHeight: 64,
                  dataRowMaxHeight: 64,
                  headingRowColor: WidgetStateProperty.all(
                    const Color(0xFFF9FAFB),
                  ),
                  columns: const [
                    DataColumn(
                      label: Text(
                        'FLAGGED USER',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B7280),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'MATCHED USER',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B7280),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'RULE / DETECTION',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B7280),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'RISK LEVEL',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B7280),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'STATUS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B7280),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'FLAGGED AT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B7280),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'ACTION',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B7280),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                  rows: items.map((item) {
                    return DataRow(
                      cells: [
                        // 1. Flagged User
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.user?.email ?? 'Unknown User',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  if (item.user != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        item.user!.role.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1D4ED8),
                                        ),
                                      ),
                                    ),
                                  if (item.user?.referralCode != null) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      item.user!.referralCode!,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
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

                        // 2. Matched User
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.relatedUser?.email ?? 'N/A',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF374151),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  if (item.relatedUser != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF7ED),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        item.relatedUser!.role.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFC2410C),
                                        ),
                                      ),
                                    ),
                                  if (item.relatedUser?.referralCode !=
                                      null) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      item.relatedUser!.referralCode!,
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

                        // 3. Rule / Detection
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.rule.replaceAll('_', ' ').toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                (item.details?.allMatchedFields.isNotEmpty ==
                                        true)
                                    ? item.details!.allMatchedFields
                                          .map((f) => f.replaceAll('_', ' '))
                                          .join(', ')
                                    : 'Identity Collision',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 4. Risk Level
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _getRiskBgColor(item.riskLevel),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _getRiskBorderColor(item.riskLevel),
                              ),
                            ),
                            child: Text(
                              item.riskLevel.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: _getRiskTextColor(item.riskLevel),
                              ),
                            ),
                          ),
                        ),

                        // 5. Status
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusBgColor(item.status),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _getStatusBorderColor(item.status),
                              ),
                            ),
                            child: Text(
                              item.status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: _getStatusTextColor(item.status),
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
            ),

          const Divider(height: 1, color: Color(0xFFE5E7EB)),

          // Pagination Bar
          _buildPaginationBar(state),
        ],
      ),
    );
  }

  Widget _buildActionCell(
    BuildContext context,
    AdminReferralFraudFlagItemModel item,
  ) {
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
              showFraudFlagDetailDialog(context: context, item: item);
            },
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.primaryNew.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Tooltip(
                message: 'View Inspection Details',
                child: Icon(
                  Icons.visibility_outlined,
                  size: 16,
                  color: AppColors.primaryNew,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        // 3-dots popup menu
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
            tooltip: 'Flag options',
            offset: const Offset(-20, 36),
            onSelected: (val) {
              if (val == 'review') {
                showFraudFlagReviewDialog(context: context, item: item);
              } else if (val == 'details') {
                showFraudFlagDetailDialog(context: context, item: item);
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
                const PopupMenuItem<String>(
                  value: 'details',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(
                        Icons.manage_search_rounded,
                        size: 16,
                        color: AppColors.primaryNew,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Inspect Evidence',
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
                const PopupMenuItem<String>(
                  value: 'review',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(
                        Icons.rate_review_outlined,
                        size: 16,
                        color: Color(0xFF059669),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Review & Resolve',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ],
                  ),
                ),
              ];
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPaginationBar(AdminReferralFraudFlagsState state) {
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
                ? 'Showing $startIdx to $endIdx of ${state.total} flags'
                : 'No flags to display',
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
                                adminReferralFraudFlagsViewModelProvider
                                    .notifier,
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
                          .read(
                            adminReferralFraudFlagsViewModelProvider.notifier,
                          )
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
                          .read(
                            adminReferralFraudFlagsViewModelProvider.notifier,
                          )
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

  Color _getRiskTextColor(String risk) {
    switch (risk.toLowerCase()) {
      case 'critical':
        return const Color(0xFF991B1B);
      case 'high':
        return const Color(0xFFC2410C);
      case 'medium':
        return const Color(0xFFB45309);
      case 'low':
      default:
        return const Color(0xFF047857);
    }
  }

  Color _getRiskBgColor(String risk) {
    switch (risk.toLowerCase()) {
      case 'critical':
        return const Color(0xFFFEF2F2);
      case 'high':
        return const Color(0xFFFFF7ED);
      case 'medium':
        return const Color(0xFFFFFBEB);
      case 'low':
      default:
        return const Color(0xFFECFDF5);
    }
  }

  Color _getRiskBorderColor(String risk) {
    switch (risk.toLowerCase()) {
      case 'critical':
        return const Color(0xFFFECACA);
      case 'high':
        return const Color(0xFFFFEDD5);
      case 'medium':
        return const Color(0xFFFDE68A);
      case 'low':
      default:
        return const Color(0xFFA7F3D0);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'cleared':
        return const Color(0xFF047857);
      case 'confirmed':
        return const Color(0xFF991B1B);
      case 'open':
      default:
        return const Color(0xFFB45309);
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'cleared':
        return const Color(0xFFECFDF5);
      case 'confirmed':
        return const Color(0xFFFEF2F2);
      case 'open':
      default:
        return const Color(0xFFFFFBEB);
    }
  }

  Color _getStatusBorderColor(String status) {
    switch (status.toLowerCase()) {
      case 'cleared':
        return const Color(0xFFA7F3D0);
      case 'confirmed':
        return const Color(0xFFFECACA);
      case 'open':
      default:
        return const Color(0xFFFDE68A);
    }
  }
}
