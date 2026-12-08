import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/referred_users_response.dart';

/// Shows the Referred Users full modal dialog on Web / Desktop.
Future<void> showReferredUsersDialog(
  BuildContext context, {
  String? defaultProgram,
}) {
  final screenWidth = MediaQuery.of(context).size.width;
  // If tested on mobile view (e.g. Chrome DevTools responsive emulation < 650px),
  // open the mobile bottom sheet automatically for the best mobile UX.
  if (screenWidth < 650) {
    return showReferredUsersBottomSheet(
      context,
      defaultProgram: defaultProgram,
    );
  }

  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780, maxHeight: 780),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ReferredUsersContent(
            defaultProgram: defaultProgram,
            isMobile: false,
            onClose: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    ),
  );
}

/// Shows the Referred Users Bottom Sheet on Mobile.
Future<void> showReferredUsersBottomSheet(
  BuildContext context, {
  String? defaultProgram,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.90,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimens.radiusLg)),
        ),
        child: ReferredUsersContent(
          defaultProgram: defaultProgram,
          isMobile: true,
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    ),
  );
}

class ReferredUsersContent extends ConsumerStatefulWidget {
  final String? defaultProgram;
  final bool isMobile;
  final VoidCallback onClose;

  const ReferredUsersContent({
    super.key,
    this.defaultProgram,
    required this.isMobile,
    required this.onClose,
  });

  @override
  ConsumerState<ReferredUsersContent> createState() => _ReferredUsersContentState();
}

class _ReferredUsersContentState extends ConsumerState<ReferredUsersContent> {
  final _searchController = TextEditingController();
  Timer? _debounceTimer;

  int _currentPage = 1;
  final int _limit = 20;
  String _selectedStatus = '--';
  DateTimeRange? _selectedDateRange;

  bool _isLoading = true;
  String? _errorMessage;
  ReferredUsersData? _data;

  final List<Map<String, String>> _statusOptions = [
    {'value': '--', 'label': 'All Statuses'},
    {'value': 'registered', 'label': 'Registered'},
    {'value': 'qualified', 'label': 'Qualified'},
    {'value': 'rejected', 'label': 'Rejected'},
    {'value': 'fraud_flagged', 'label': 'Fraud Flagged'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() => _currentPage = 1);
      _fetchData();
    });
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    String? fromParam;
    String? toParam;
    if (_selectedDateRange != null) {
      final start = _selectedDateRange!.start;
      final end = _selectedDateRange!.end;
      fromParam = DateTime.utc(start.year, start.month, start.day, 0, 0, 0).toIso8601String();
      toParam = DateTime.utc(end.year, end.month, end.day, 23, 59, 59, 999).toIso8601String();
    }

    try {
      final repo = ref.read(referralRepositoryProvider);
      final res = await repo.fetchReferredUsers(
        page: _currentPage,
        limit: _limit,
        program: widget.defaultProgram?.toLowerCase(),
        status: _selectedStatus == '--' ? null : _selectedStatus,
        search: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
        from: fromParam,
        to: toParam,
      );

      if (!mounted) return;

      if (res.success) {
        setState(() {
          _data = res.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = res.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _goToPage(int page) {
    if (page < 1 || (_data != null && page > _data!.totalPages)) return;
    setState(() => _currentPage = page);
    _fetchData();
  }

  bool get _isNarrow =>
      widget.isMobile || MediaQuery.of(context).size.width < 650;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Drag Handle (Mobile only) ───────────────────────────
        if (_isNarrow) ...[
          const SizedBox(height: AppDimens.sm),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
              ),
            ),
          ),
          const SizedBox(height: AppDimens.xs),
        ],

        // ── Header Bar ──────────────────────────────────────────
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppDimens.lg,
            _isNarrow ? AppDimens.sm : AppDimens.lg,
            AppDimens.md,
            AppDimens.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.defaultProgram == 'provider'
                          ? 'Your Referred Providers'
                          : 'Referred Friends & Family',
                      style: TextStyle(
                        fontSize: _isNarrow ? AppDimens.fontLg : AppDimens.fontXl,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (_data != null)
                      Text(
                        'Total ${_data!.total} referral${_data!.total == 1 ? '' : 's'} found',
                        style: const TextStyle(
                          fontSize: AppDimens.fontSm,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: widget.onClose,
                icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                tooltip: 'Close',
              ),
            ],
          ),
        ),

        const Divider(height: 1, color: AppColors.cardBorder),

        // ── Filter Controls ─────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.lg, vertical: AppDimens.md),
          child: _buildFilterBar(),
        ),

        const Divider(height: 1, color: AppColors.cardBorder),

        // ── List View Body ──────────────────────────────────────
        Expanded(
          child: _buildBody(),
        ),

        const Divider(height: 1, color: AppColors.cardBorder),

        // ── Pagination Footer ───────────────────────────────────
        _buildPaginationFooter(),
      ],
    );
  }

  Widget _buildFilterBar() {
    if (_isNarrow) {
      return Column(
        children: [
          _buildSearchField(),
          const SizedBox(height: AppDimens.sm),
          Row(
            children: [
              Expanded(child: _buildStatusDropdown()),
              const SizedBox(width: AppDimens.sm),
              Expanded(child: _buildWebDateButton()),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: _buildSearchField()),
        const SizedBox(width: AppDimens.sm),
        SizedBox(width: 160, child: _buildStatusDropdown()),
        const SizedBox(width: AppDimens.sm),
        _buildWebDateButton(),
      ],
    );
  }

  Widget _buildWebDateButton() {
    final hasDate = _selectedDateRange != null;
    final dateFormat = DateFormat('dd MMM yyyy');
    final label = hasDate
        ? '${dateFormat.format(_selectedDateRange!.start)} – ${dateFormat.format(_selectedDateRange!.end)}'
        : 'Filter by Date';

    return InkWell(
      onTap: _showWebDateFilterDialog,
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
        decoration: BoxDecoration(
          color: hasDate ? const Color(0xFFECFDF5) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(
            color: hasDate ? AppColors.primary : AppColors.cardBorder,
            width: hasDate ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month_rounded,
              size: 18,
              color: hasDate ? AppColors.primaryDark : AppColors.textSecondary,
            ),
            const SizedBox(width: AppDimens.sm),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: AppDimens.fontSm,
                  fontWeight: hasDate ? FontWeight.w600 : FontWeight.w500,
                  color: hasDate ? AppColors.primaryDark : AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppDimens.xs),
            if (hasDate)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDateRange = null;
                    _currentPage = 1;
                  });
                  _fetchData();
                },
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Color(0xFFD1FAE5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              )
            else
              const Icon(
                Icons.arrow_drop_down_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showWebDateFilterDialog() async {
    final result = await showDialog<_WebDateRangeResult>(
      context: context,
      barrierColor: const Color(0x33000000),
      builder: (context) => _WebDateRangeDialog(
        initialRange: _selectedDateRange,
      ),
    );

    if (result == null) return;

    if (result.cleared) {
      setState(() {
        _selectedDateRange = null;
        _currentPage = 1;
      });
      _fetchData();
    } else if (result.range != null) {
      setState(() {
        _selectedDateRange = result.range;
        _currentPage = 1;
      });
      _fetchData();
    }
  }

  Widget _buildSearchField() {
    return SizedBox(
      height: 42,
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search by name or email...',
          hintStyle: const TextStyle(fontSize: AppDimens.fontSm, color: AppColors.textHint),
          prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textSecondary),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _currentPage = 1);
                    _fetchData();
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(horizontal: AppDimens.smMd),
          filled: true,
          fillColor: const Color(0xFFF9FAFB),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            borderSide: const BorderSide(color: AppColors.cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusDropdown() {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.sm),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedStatus,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
          style: const TextStyle(
            fontSize: AppDimens.fontSm,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          items: _statusOptions.map((opt) {
            return DropdownMenuItem<String>(
              value: opt['value'],
              child: Text(
                opt['label']!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val == null || val == _selectedStatus) return;
            setState(() {
              _selectedStatus = val;
              _currentPage = 1;
            });
            _fetchData();
          },
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppDimens.xl),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 40),
              const SizedBox(height: AppDimens.sm),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppDimens.md),
              OutlinedButton.icon(
                onPressed: _fetchData,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final items = _data?.items ?? [];
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.people_outline_rounded, size: 48, color: AppColors.textHint),
              const SizedBox(height: AppDimens.md),
              const Text(
                'No referred users found',
                style: TextStyle(
                  fontSize: AppDimens.fontLg,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimens.xs),
              Text(
                _searchController.text.isNotEmpty || _selectedStatus != '--' || _selectedDateRange != null
                    ? 'Try adjusting your search, status, or date filter.'
                    : 'Share your referral link with friends to get started!',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: AppDimens.fontSm, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.lg, vertical: AppDimens.sm),
      itemCount: items.length,
      separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.cardBorder),
      itemBuilder: (context, index) {
        final item = items[index];
        return ReferredUserTile(item: item);
      },
    );
  }

  Widget _buildPaginationFooter() {
    final totalPages = _data?.totalPages ?? 1;
    final totalItems = _data?.total ?? 0;
    final startItem = totalItems == 0 ? 0 : ((_currentPage - 1) * _limit) + 1;
    final endItem = (_currentPage * _limit) > totalItems ? totalItems : (_currentPage * _limit);

    if (_isNarrow) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.md, vertical: AppDimens.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  totalItems == 0 ? '0 of 0' : 'Showing $startItem–$endItem of $totalItems',
                  style: const TextStyle(
                    fontSize: AppDimens.fontXs,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  'Page $_currentPage of $totalPages',
                  style: const TextStyle(
                    fontSize: AppDimens.fontXs,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _PaginationArrowButton(
                  icon: Icons.chevron_left_rounded,
                  enabled: _currentPage > 1,
                  onTap: () => _goToPage(_currentPage - 1),
                ),
                const SizedBox(width: AppDimens.xs),
                ..._buildPageNumbers(totalPages, isMobile: true),
                const SizedBox(width: AppDimens.xs),
                _PaginationArrowButton(
                  icon: Icons.chevron_right_rounded,
                  enabled: _currentPage < totalPages,
                  onTap: () => _goToPage(_currentPage + 1),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.lg, vertical: AppDimens.md),
      child: Row(
        children: [
          // Items indicator text
          Expanded(
            child: Text(
              totalItems == 0
                  ? '0 of 0'
                  : 'Showing $startItem–$endItem of $totalItems',
              style: const TextStyle(
                fontSize: AppDimens.fontSm,
                color: AppColors.textSecondary,
              ),
            ),
          ),

          // Pagination buttons: < 1 2 3 >
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Prev Button
              _PaginationArrowButton(
                icon: Icons.chevron_left_rounded,
                enabled: _currentPage > 1,
                onTap: () => _goToPage(_currentPage - 1),
              ),
              const SizedBox(width: AppDimens.xs),

              // Page Numbers (Responsive up to 5 numbers)
              ..._buildPageNumbers(totalPages, isMobile: false),

              const SizedBox(width: AppDimens.xs),
              // Next Button
              _PaginationArrowButton(
                icon: Icons.chevron_right_rounded,
                enabled: _currentPage < totalPages,
                onTap: () => _goToPage(_currentPage + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPageNumbers(int totalPages, {bool isMobile = false}) {
    if (totalPages <= 1) {
      return [
        _PageNumberButton(page: 1, isSelected: true, onTap: () {}),
      ];
    }

    final pages = <int>[];
    final maxPages = isMobile ? 3 : 5;

    if (totalPages <= maxPages) {
      for (int i = 1; i <= totalPages; i++) {
        pages.add(i);
      }
    } else {
      if (isMobile) {
        if (_currentPage == 1) {
          pages.addAll([1, 2, totalPages]);
        } else if (_currentPage == totalPages) {
          pages.addAll([1, totalPages - 1, totalPages]);
        } else {
          pages.addAll([_currentPage - 1, _currentPage, _currentPage + 1]);
        }
      } else {
        if (_currentPage <= 3) {
          pages.addAll([1, 2, 3, 4, totalPages]);
        } else if (_currentPage >= totalPages - 2) {
          pages.addAll([1, totalPages - 3, totalPages - 2, totalPages - 1, totalPages]);
        } else {
          pages.addAll([1, _currentPage - 1, _currentPage, _currentPage + 1, totalPages]);
        }
      }
    }

    return pages.map((p) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: _PageNumberButton(
          page: p,
          isSelected: p == _currentPage,
          onTap: () => _goToPage(p),
        ),
      );
    }).toList();
  }
}

class _PaginationArrowButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _PaginationArrowButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border.all(color: enabled ? AppColors.cardBorder : const Color(0xFFF3F4F6)),
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          color: enabled ? AppColors.surface : const Color(0xFFF9FAFB),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? AppColors.textPrimary : AppColors.textHint,
        ),
      ),
    );
  }
}

class _PageNumberButton extends StatelessWidget {
  final int page;
  final bool isSelected;
  final VoidCallback onTap;

  const _PageNumberButton({
    required this.page,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isSelected ? null : onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.cardBorder,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          '$page',
          style: TextStyle(
            fontSize: AppDimens.fontSm,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Shared responsive tile component for showing a referred user
/// Used both in main dashboard wallet preview cards and in the full modal/bottomsheet.
class ReferredUserTile extends StatelessWidget {
  final ReferredUserItem item;

  const ReferredUserTile({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final regDate = item.registeredAt != null
        ? dateFormat.format(item.registeredAt!)
        : 'Recently';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Avatar ───────────────────────────────────────────────
          CircleAvatar(
            radius: 20,
            backgroundColor: item.isQualified
                ? const Color(0xFFECFDF5)
                : (item.isRejected || item.isFraudFlagged
                    ? const Color(0xFFFEF2F2)
                    : const Color(0xFFF3F4F6)),
            child: Text(
              item.initials,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: item.isQualified
                    ? AppColors.success
                    : (item.isRejected || item.isFraudFlagged
                        ? AppColors.error
                        : AppColors.textSecondary),
              ),
            ),
          ),
          const SizedBox(width: AppDimens.md),

          // ── Center Info: Name, Role Tag, Masked Email, Joined Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.displayName,
                        style: const TextStyle(
                          fontSize: AppDimens.fontMd,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (item.referredRole.isNotEmpty) ...[
                      const SizedBox(width: AppDimens.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        ),
                        child: Text(
                          item.referredRole.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (item.referredUser?.maskedEmail != null &&
                    item.referredUser!.maskedEmail!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.referredUser!.maskedEmail!,
                    style: const TextStyle(
                      fontSize: AppDimens.fontXs,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 3),
                Text(
                  'Joined $regDate',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textHint,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimens.md),

          // ── Right Side: Status Badge (Replacing "Pending") ────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatusBadge(),
              if (item.isQualified && item.rewardEarned > 0) ...[
                const SizedBox(height: 2),
                Text(
                  '+\$${item.rewardEarned.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color bg;
    Color fg;

    if (item.isQualified) {
      bg = const Color(0xFFECFDF5);
      fg = const Color(0xFF047857);
    } else if (item.isRejected) {
      bg = const Color(0xFFFEF2F2);
      fg = const Color(0xFFB91C1C);
    } else if (item.isFraudFlagged) {
      bg = const Color(0xFFFDF4FF);
      fg = const Color(0xFF7E22CE);
    } else {
      // registered / default
      bg = const Color(0xFFFFFBEB);
      fg = const Color(0xFFD97706);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
      ),
      child: Text(
        item.statusDisplay,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

typedef _WebDateRangeResult = WebDateRangeResult;
typedef _WebDateRangeDialog = WebDateRangeDialog;

class WebDateRangeResult {
  final bool cleared;
  final DateTimeRange? range;

  const WebDateRangeResult({this.cleared = false, this.range});
}

class WebDateRangeDialog extends StatefulWidget {
  final DateTimeRange? initialRange;

  const WebDateRangeDialog({super.key, this.initialRange});

  @override
  State<WebDateRangeDialog> createState() => _WebDateRangeDialogState();
}

class _WebDateRangeDialogState extends State<WebDateRangeDialog> {
  DateTime? _from;
  DateTime? _to;
  String? _activePreset;

  @override
  void initState() {
    super.initState();
    _from = widget.initialRange?.start;
    _to = widget.initialRange?.end;
  }

  void _applyPreset(String label, DateTime start, DateTime end) {
    setState(() {
      _activePreset = label;
      _from = start;
      _to = end;
    });
  }

  Future<void> _pickSingleDate({required bool isFrom}) async {
    final now = DateTime.now();
    final initialDate = isFrom ? (_from ?? now) : (_to ?? _from ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _activePreset = null;
        if (isFrom) {
          _from = picked;
          if (_to != null && _to!.isBefore(picked)) {
            _to = picked;
          }
        } else {
          _to = picked;
          if (_from != null && _from!.isAfter(picked)) {
            _from = picked;
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 460;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header ──────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.lg,
                    AppDimens.mdLg,
                    AppDimens.md,
                    AppDimens.sm,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                      const SizedBox(width: AppDimens.sm),
                      const Text(
                        'Filter by Date Range',
                        style: TextStyle(
                          fontSize: AppDimens.fontLg,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1, color: AppColors.cardBorder),

                Padding(
                  padding: const EdgeInsets.all(AppDimens.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Quick Presets ─────────────────────────────
                      const Text(
                        'QUICK PRESETS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.6,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppDimens.sm),
                      Wrap(
                        spacing: AppDimens.sm,
                        runSpacing: AppDimens.xs,
                        children: [
                          _buildPresetChip('Today', () {
                            _applyPreset('Today', today, today);
                          }),
                          _buildPresetChip('Yesterday', () {
                            final yesterday = today.subtract(const Duration(days: 1));
                            _applyPreset('Yesterday', yesterday, yesterday);
                          }),
                          _buildPresetChip('Last 7 Days', () {
                            final start = today.subtract(const Duration(days: 6));
                            _applyPreset('Last 7 Days', start, today);
                          }),
                          _buildPresetChip('Last 30 Days', () {
                            final start = today.subtract(const Duration(days: 29));
                            _applyPreset('Last 30 Days', start, today);
                          }),
                          _buildPresetChip('This Month', () {
                            final start = DateTime(now.year, now.month, 1);
                            _applyPreset('This Month', start, today);
                          }),
                          _buildPresetChip('Last Month', () {
                            final start = DateTime(now.year, now.month - 1, 1);
                            final end = DateTime(now.year, now.month, 0);
                            _applyPreset('Last Month', start, end);
                          }),
                        ],
                      ),

                      const SizedBox(height: AppDimens.lg),

                      // ── Custom Range Pickers ───────────────────────
                      const Text(
                        'CUSTOM DATE RANGE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.6,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppDimens.sm),
                      Row(
                        children: [
                          // From Box
                          Expanded(
                            child: _buildDateInputBox(
                              label: 'From',
                              value: _from != null ? dateFormat.format(_from!) : 'Select start',
                              isSelected: _from != null,
                              onTap: () => _pickSingleDate(isFrom: true),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: AppDimens.sm),
                            child: Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.textHint),
                          ),
                          // To Box
                          Expanded(
                            child: _buildDateInputBox(
                              label: 'To',
                              value: _to != null ? dateFormat.format(_to!) : 'Select end',
                              isSelected: _to != null,
                              onTap: () => _pickSingleDate(isFrom: false),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1, color: AppColors.cardBorder),

                // ── Action Buttons ──────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.lg,
                    vertical: AppDimens.md,
                  ),
                  child: isNarrow
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => Navigator.of(context).pop(),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: AppColors.cardBorder),
                                      minimumSize: const Size(0, 38),
                                      padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
                                    ),
                                    child: const Text('Cancel'),
                                  ),
                                ),
                                const SizedBox(width: AppDimens.sm),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(0, 38),
                                      padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
                                      elevation: 0,
                                    ),
                                    onPressed: () {
                                      if (_from != null && _to != null) {
                                        Navigator.of(context).pop(
                                          _WebDateRangeResult(
                                            range: DateTimeRange(start: _from!, end: _to!),
                                          ),
                                        );
                                      } else if (_from != null) {
                                        Navigator.of(context).pop(
                                          _WebDateRangeResult(
                                            range: DateTimeRange(start: _from!, end: _from!),
                                          ),
                                        );
                                      } else {
                                        Navigator.of(context).pop();
                                      }
                                    },
                                    child: const Text('Apply Filter'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppDimens.xs),
                            TextButton.icon(
                              icon: const Icon(Icons.refresh_rounded, size: 16),
                              label: const Text('Clear Filter'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.textSecondary,
                                minimumSize: const Size(0, 36),
                              ),
                              onPressed: () {
                                Navigator.of(context).pop(const _WebDateRangeResult(cleared: true));
                              },
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            TextButton.icon(
                              icon: const Icon(Icons.refresh_rounded, size: 16),
                              label: const Text('Clear Filter'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.textSecondary,
                              ),
                              onPressed: () {
                                Navigator.of(context).pop(const _WebDateRangeResult(cleared: true));
                              },
                            ),
                            const Spacer(),
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.cardBorder),
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
                              ),
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: AppDimens.sm),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(horizontal: AppDimens.lg),
                                elevation: 0,
                              ),
                              onPressed: () {
                                if (_from != null && _to != null) {
                                  Navigator.of(context).pop(
                                    _WebDateRangeResult(
                                      range: DateTimeRange(start: _from!, end: _to!),
                                    ),
                                  );
                                } else if (_from != null) {
                                  Navigator.of(context).pop(
                                    _WebDateRangeResult(
                                      range: DateTimeRange(start: _from!, end: _from!),
                                    ),
                                  );
                                } else {
                                  Navigator.of(context).pop();
                                }
                              },
                              child: const Text('Apply Filter'),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPresetChip(String label, VoidCallback onTap) {
    final isSelected = _activePreset == label;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.smMd, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFECFDF5) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.cardBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildDateInputBox({
    required String label,
    required String value,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.smMd, vertical: AppDimens.sm),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF9FAFB) : Colors.white,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.cardBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.primary),
                const SizedBox(width: AppDimens.xs),
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: AppDimens.fontSm,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? AppColors.textPrimary : AppColors.textHint,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
