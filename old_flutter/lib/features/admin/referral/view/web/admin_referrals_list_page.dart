import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/date_picker_utils.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/dialog/referral_detail_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/viewmodel/admin_referral_list_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';

class AdminReferralsListPage extends ConsumerStatefulWidget {
  const AdminReferralsListPage({super.key});

  @override
  ConsumerState<AdminReferralsListPage> createState() =>
      _AdminReferralsListPageState();
}

class _AdminReferralsListPageState
    extends ConsumerState<AdminReferralsListPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  final DateFormat _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange(
    BuildContext context,
    AdminReferralListState state,
  ) async {
    final picked = await showWebDateRangePicker(
      context: context,
      initialDateRange: state.fromDate != null && state.toDate != null
          ? DateTimeRange(start: state.fromDate!, end: state.toDate!)
          : null,
    );

    if (picked != null) {
      ref
          .read(adminReferralListViewModelProvider.notifier)
          .setDateRange(picked.start, picked.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminReferralListViewModelProvider);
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
            // const PageBar(title: 'Referrals Ledger'),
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

                        // Filters Toolbar
                        _buildFilterBar(context, state),
                        const SizedBox(height: 18),

                        // Referrals Ledger Table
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

  Widget _buildHeader(BuildContext context, AdminReferralListState state) {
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
                    'Referral Ledger',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Container(
                  //   padding: const EdgeInsets.symmetric(
                  //     horizontal: 8,
                  //     vertical: 2,
                  //   ),
                  //   decoration: BoxDecoration(
                  //     color: const Color(0xFFEFF6FF),
                  //     borderRadius: BorderRadius.circular(12),
                  //     border: Border.all(color: const Color(0xFFBFDBFE)),
                  //   ),
                  //   child: Text(
                  //     '${state.total} Referrals',
                  //     style: const TextStyle(
                  //       fontSize: 11,
                  //       fontWeight: FontWeight.bold,
                  //       color: Color(0xFF1D4ED8),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              const SizedBox(height: 4),
              // const Text(
              //   'Complete audit trail of user referrals, inviter connections, registration conversions, and milestone qualifications.',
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
                    .read(adminReferralListViewModelProvider.notifier)
                    .loadReferrals(),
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

  Widget _buildFilterBar(BuildContext context, AdminReferralListState state) {
    final hasDate = state.fromDate != null && state.toDate != null;
    final dateRangeLabel = hasDate
        ? '${DateFormat('dd MMM').format(state.fromDate!)} - ${DateFormat('dd MMM').format(state.toDate!)}'
        : 'Filter Date';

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
                      .read(adminReferralListViewModelProvider.notifier)
                      .setSearchQuery(val);
                },
                onSubmitted: (val) {
                  ref
                      .read(adminReferralListViewModelProvider.notifier)
                      .submitSearch(val);
                },
                decoration: InputDecoration(
                  hintText: 'Search user, email, ref code...',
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
                                  adminReferralListViewModelProvider.notifier,
                                )
                                .submitSearch('');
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

          // Right: Program Dropdown, Status Dropdown, Date Range, Reset
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Program Dropdown
              _buildDropdownFilter(
                label: 'Program',
                value: state.programFilter,
                items: const [
                  DropdownMenuItem(value: '--', child: Text('All Programs')),
                  DropdownMenuItem(
                    value: 'provider',
                    child: Text('Provider Program'),
                  ),
                  DropdownMenuItem(
                    value: 'seeker',
                    child: Text('Seeker Program'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    ref
                        .read(adminReferralListViewModelProvider.notifier)
                        .setProgramFilter(val);
                  }
                },
              ),

              // Status Dropdown
              _buildDropdownFilter(
                label: 'Status',
                value: state.statusFilter,
                items: const [
                  DropdownMenuItem(value: '--', child: Text('All Statuses')),
                  DropdownMenuItem(
                    value: 'registered',
                    child: Text('Registered'),
                  ),
                  DropdownMenuItem(
                    value: 'qualified',
                    child: Text('Qualified'),
                  ),
                  DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
                  DropdownMenuItem(
                    value: 'fraud_flagged',
                    child: Text('Fraud Flagged'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    ref
                        .read(adminReferralListViewModelProvider.notifier)
                        .setStatusFilter(val);
                  }
                },
              ),

              // Date Range Picker Button
              InkWell(
                onTap: () => _pickDateRange(context, state),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: hasDate
                        ? AppColors.primaryNew.withValues(alpha: 0.06)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: hasDate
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
                        color: hasDate
                            ? AppColors.primaryNew
                            : const Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        dateRangeLabel,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: hasDate
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: hasDate
                              ? AppColors.primaryNew
                              : const Color(0xFF374151),
                        ),
                      ),
                      if (hasDate) ...[
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => ref
                              .read(adminReferralListViewModelProvider.notifier)
                              .clearDateRange(),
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

              // Reset Filters
              if (state.programFilter != '--' ||
                  state.statusFilter != '--' ||
                  state.searchQuery.isNotEmpty ||
                  hasDate)
                TextButton.icon(
                  onPressed: () {
                    _searchCtrl.clear();
                    ref
                        .read(adminReferralListViewModelProvider.notifier)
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

  Widget _buildTableCard(BuildContext context, AdminReferralListState state) {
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
                      'All Referrals Ledger',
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
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                  ],
                ),
                if (state.isLoading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),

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
                        Icons.share_outlined,
                        size: 26,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No referral records found',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'No referral connection records match the selected filters.',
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
                        'REFERRER (INVITER)',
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
                        'REFERRED (INVITEE)',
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
                        'CODE / CHANNEL',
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
                        'REGISTERED AT',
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
                    final referrer = item.referrer;
                    final referred = item.referred;
                    final referrerRole =
                        item.referrerRole ?? referrer?.role ?? 'N/A';
                    final referredRole =
                        item.referredRole ?? referred?.role ?? 'N/A';

                    return DataRow(
                      cells: [
                        // 1. Referrer (Inviter)
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                referrer?.profile?.fullName ??
                                    referrer?.email ??
                                    'Unknown Referrer',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  if (referrer != null)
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
                                        referrerRole.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1D4ED8),
                                        ),
                                      ),
                                    ),
                                  if (referrer?.email != null &&
                                      referrer?.profile?.fullName != null) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      referrer!.email,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF6B7280),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),

                        // 2. Referred (Invitee)
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                referred?.profile?.fullName ??
                                    referred?.email ??
                                    'Unknown User',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  if (referred != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFECFDF5),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        referredRole.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF047857),
                                        ),
                                      ),
                                    ),
                                  if (referred?.email != null &&
                                      referred?.profile?.fullName != null) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      referred!.email,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF6B7280),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),

                        // 3. Code & Channel
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.referralCode,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryNew,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.source.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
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
                              item.status.replaceAll('_', ' ').toUpperCase(),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: _getStatusTextColor(item.status),
                              ),
                            ),
                          ),
                        ),

                        // 6. Registered Date
                        DataCell(
                          Text(
                            _formatDate(item.registeredAt ?? item.createdAt),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),

                        // 7. Action: Eye Icon
                        DataCell(
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              hoverColor: AppColors.primaryNew.withValues(
                                alpha: 0.1,
                              ),
                              onTap: () {
                                showReferralDetailDialog(
                                  context: context,
                                  item: item,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryNew.withValues(
                                    alpha: 0.08,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Tooltip(
                                  message: 'View Connection Details',
                                  child: Icon(
                                    Icons.visibility_outlined,
                                    size: 16,
                                    color: AppColors.primaryNew,
                                  ),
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

          const Divider(height: 1, color: Color(0xFFE5E7EB)),

          // Pagination Bar
          _buildPaginationBar(state),
        ],
      ),
    );
  }

  Widget _buildPaginationBar(AdminReferralListState state) {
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
                ? 'Showing $startIdx to $endIdx of ${state.total} referrals'
                : 'No referrals to display',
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
                              .read(adminReferralListViewModelProvider.notifier)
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
                          .read(adminReferralListViewModelProvider.notifier)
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
                          .read(adminReferralListViewModelProvider.notifier)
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

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'qualified':
        return const Color(0xFF047857);
      case 'registered':
        return const Color(0xFF1D4ED8);
      case 'fraud_flagged':
        return const Color(0xFFB45309);
      case 'rejected':
      default:
        return const Color(0xFF991B1B);
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'qualified':
        return const Color(0xFFECFDF5);
      case 'registered':
        return const Color(0xFFEFF6FF);
      case 'fraud_flagged':
        return const Color(0xFFFFFBEB);
      case 'rejected':
      default:
        return const Color(0xFFFEF2F2);
    }
  }

  Color _getStatusBorderColor(String status) {
    switch (status.toLowerCase()) {
      case 'qualified':
        return const Color(0xFFA7F3D0);
      case 'registered':
        return const Color(0xFFBFDBFE);
      case 'fraud_flagged':
        return const Color(0xFFFDE68A);
      case 'rejected':
      default:
        return const Color(0xFFFECACA);
    }
  }
}
