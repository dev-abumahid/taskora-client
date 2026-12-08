import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/view/referred_users_modal.dart';
import 'package:service_marketplace_au_frontend/features/referral/viewmodel/wallet_rewards_provider.dart';

/// Opens the full modal dialog on Web / Desktop or Bottom Sheet on Mobile.
Future<void> showAllWalletRewards(
  BuildContext context, {
  required String program,
}) {
  final screenWidth = MediaQuery.of(context).size.width;
  if (screenWidth < 650) {
    return showWalletRewardsBottomSheet(context, program: program);
  } else {
    return showWalletRewardsDialog(context, program: program);
  }
}

/// Web Modal Dialog for Reward History (inspired by Referred Providers dialog).
Future<void> showWalletRewardsDialog(
  BuildContext context, {
  required String program,
}) {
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
          child: WalletRewardsDialogContent(
            program: program,
            onClose: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    ),
  );
}

/// Mobile Bottom Sheet for Reward History with scroll-based pagination.
Future<void> showWalletRewardsBottomSheet(
  BuildContext context, {
  required String program,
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
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppDimens.radiusLg)),
        ),
        child: WalletRewardsBottomSheetContent(
          program: program,
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. INLINE SECTION (MAIN PAGE CARD - 1ST 5 ITEMS)
// ─────────────────────────────────────────────────────────────────────────────
class WalletRewardsHistorySection extends ConsumerWidget {
  final String program; // 'provider' or 'seeker'
  final bool isMobile;
  final Widget? headerWidget;

  const WalletRewardsHistorySection({
    super.key,
    required this.program,
    required this.isMobile,
    this.headerWidget,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = WalletRewardsQuery(
      program: program,
      page: 1,
      limit: 5,
    );
    final rewardsAsync = ref.watch(walletRewardsProvider(query));
    final isProvider = program.toLowerCase() == 'provider';
    final cardTitle = isProvider ? 'Reward History' : 'Cashback History';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (headerWidget != null) ...[
          headerWidget!,
          const SizedBox(height: AppDimens.md),
        ],
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: rewardsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppDimens.xl3),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Padding(
              padding: const EdgeInsets.all(AppDimens.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.error,
                    size: 36,
                  ),
                  const SizedBox(height: AppDimens.sm),
                  Text(
                    'Failed to load rewards: $err',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: AppDimens.fontSm,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.md),
                  OutlinedButton.icon(
                    onPressed: () =>
                        ref.invalidate(walletRewardsProvider(query)),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
            data: (response) {
              final items = response.data.items;
              final total = response.data.total;
              final previewItems = items.take(5).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Card Header with Title and "View all"
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.lg,
                      vertical: AppDimens.md,
                    ),
                    child: Row(
                      children: [
                        Text(
                          cardTitle,
                          style: TextStyle(
                            fontSize: isMobile
                                ? AppDimens.fontLg
                                : AppDimens.fontXl,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        if (total > 0)
                          TextButton(
                            onPressed: () => showAllWalletRewards(
                              context,
                              program: program,
                            ),
                            child: const Text('View all'),
                          ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.cardBorder),

                  if (previewItems.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.xl,
                        vertical: AppDimens.xl3,
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppDimens.md),
                            decoration: const BoxDecoration(
                              color: AppColors.background,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.receipt_long_outlined,
                              size: 36,
                              color: AppColors.textHint,
                            ),
                          ),
                          const SizedBox(height: AppDimens.md),
                          const Text(
                            'No reward records found',
                            style: TextStyle(
                              fontSize: AppDimens.fontMd,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Rewards will appear here once qualifying referral or task activities occur.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppDimens.fontSm,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    for (var i = 0; i < previewItems.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: AppColors.cardBorder),
                      RewardItemTile(
                        item: previewItems[i],
                        isMobile: isMobile,
                      ),
                    ],
                    if (total > 5) ...[
                      const Divider(height: 1, color: AppColors.cardBorder),
                      InkWell(
                        onTap: () => showAllWalletRewards(
                          context,
                          program: program,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppDimens.md),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View all $total records',
                                  style: const TextStyle(
                                    fontSize: AppDimens.fontSm,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 12,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. WEB MODAL DIALOG CONTENT (INSPIRED BY REFERRED PROVIDERS TAB)
// ─────────────────────────────────────────────────────────────────────────────
class WalletRewardsDialogContent extends ConsumerStatefulWidget {
  final String program;
  final VoidCallback onClose;

  const WalletRewardsDialogContent({
    super.key,
    required this.program,
    required this.onClose,
  });

  @override
  ConsumerState<WalletRewardsDialogContent> createState() =>
      _WalletRewardsDialogContentState();
}

class _WalletRewardsDialogContentState
    extends ConsumerState<WalletRewardsDialogContent> {
  int _currentPage = 1;
  final int _limit = 10;
  String? _selectedStatus;
  String? _selectedRewardType;
  DateTimeRange? _selectedDateRange;

  bool _isLoading = true;
  String? _errorMessage;
  WalletRewardsData? _data;

  List<({String key, String label})> get _statusOptions {
    final isProvider = widget.program.toLowerCase() == 'provider';
    if (isProvider) {
      return const [
        (key: '--', label: 'All Statuses'),
        (key: 'pending', label: 'Pending'),
        (key: 'on_hold', label: 'On Hold'),
        (key: 'available', label: 'Withdrawable'),
        (key: 'withdrawn', label: 'Withdrawn'),
        (key: 'cancelled', label: 'Cancelled'),
        (key: 'reversed', label: 'Reversed'),
        (key: 'rejected', label: 'Rejected'),
      ];
    } else {
      return const [
        (key: '--', label: 'All Statuses'),
        (key: 'pending', label: 'Pending'),
        (key: 'on_hold', label: 'On Hold'),
        (key: 'available', label: 'Available'),
        (key: 'redeemed', label: 'Redeemed'),
        (key: 'cancelled', label: 'Cancelled'),
        (key: 'reversed', label: 'Reversed'),
        (key: 'rejected', label: 'Rejected'),
      ];
    }
  }

  List<({String key, String label})> get _rewardTypeOptions {
    final isProvider = widget.program.toLowerCase() == 'provider';
    if (isProvider) {
      return const [
        (key: '--', label: 'All Reward Types'),
        (key: 'provider_registration_reward', label: 'Registration Reward'),
        (key: 'provider_referral_reward', label: 'Referral Reward'),
      ];
    } else {
      return const [
        (key: '--', label: 'All Cashback Types'),
        (key: 'seeker_first_task_cashback', label: 'Registration Cashback'),
        (key: 'seeker_referral_cashback', label: 'Referral Cashback'),
      ];
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      String? fromParam;
      String? toParam;
      if (_selectedDateRange != null) {
        final start = _selectedDateRange!.start;
        final end = _selectedDateRange!.end;
        fromParam = DateTime.utc(start.year, start.month, start.day, 0, 0, 0).toIso8601String();
        toParam = DateTime.utc(end.year, end.month, end.day, 23, 59, 59, 999).toIso8601String();
      }

      final repo = ref.read(referralRepositoryProvider);
      final res = await repo.fetchWalletRewards(
        page: _currentPage,
        limit: _limit,
        program: widget.program,
        status: _selectedStatus == '--' ? null : _selectedStatus,
        rewardType: _selectedRewardType == '--' ? null : _selectedRewardType,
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

  @override
  Widget build(BuildContext context) {
    final isProvider = widget.program.toLowerCase() == 'provider';
    final dialogTitle =
        isProvider ? 'Your Reward History' : 'Your Cashback & Rewards';

    return Column(
      children: [
        // ── Header Bar ──────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.lg,
            AppDimens.lg,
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
                      dialogTitle,
                      style: const TextStyle(
                        fontSize: AppDimens.fontXl,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (_data != null)
                      Text(
                        'Total ${_data!.total} record${_data!.total == 1 ? '' : 's'} found',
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
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                ),
                tooltip: 'Close',
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.cardBorder),

        // ── Filter Controls ─────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.lg,
            vertical: AppDimens.md,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: _buildFilterDropdown(
                  value: _selectedRewardType ?? '--',
                  items: _rewardTypeOptions,
                  onChanged: (val) {
                    setState(() {
                      _selectedRewardType = val;
                      _currentPage = 1;
                    });
                    _fetchData();
                  },
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              Expanded(
                flex: 3,
                child: _buildFilterDropdown(
                  value: _selectedStatus ?? '--',
                  items: _statusOptions,
                  onChanged: (val) {
                    setState(() {
                      _selectedStatus = val;
                      _currentPage = 1;
                    });
                    _fetchData();
                  },
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              _buildWebDateButton(),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.cardBorder),

        // ── Body ────────────────────────────────────────────────
        Expanded(
          child: _buildBody(),
        ),

        const Divider(height: 1, color: AppColors.cardBorder),

        // ── Pagination Footer ───────────────────────────────────
        _buildPaginationFooter(),
      ],
    );
  }

  Widget _buildFilterDropdown({
    required String value,
    required List<({String key, String label})> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.md, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          style: const TextStyle(
            fontSize: AppDimens.fontSm,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          items: items.map((opt) {
            return DropdownMenuItem(
              value: opt.key,
              child: Text(opt.label, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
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
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.smMd),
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
              size: 16,
              color: hasDate ? AppColors.primaryDark : AppColors.textSecondary,
            ),
            const SizedBox(width: AppDimens.xs),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: AppDimens.fontXs,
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
                  padding: const EdgeInsets.only(left: 2),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Color(0xFFD1FAE5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 12,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              )
            else
              const Icon(
                Icons.arrow_drop_down_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showWebDateFilterDialog() async {
    final result = await showDialog<WebDateRangeResult>(
      context: context,
      barrierColor: const Color(0x33000000),
      builder: (context) => WebDateRangeDialog(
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

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.error,
                size: 36,
              ),
              const SizedBox(height: AppDimens.sm),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.error),
              ),
              const SizedBox(height: AppDimens.md),
              OutlinedButton.icon(
                onPressed: _fetchData,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final items = _data?.items ?? [];
    if (items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppDimens.xl2),
          child: Text(
            'No records match this filter.',
            style: TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppDimens.md),
      itemCount: items.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: AppColors.cardBorder),
      itemBuilder: (context, index) {
        return RewardItemTile(
          item: items[index],
          isMobile: false,
        );
      },
    );
  }

  Widget _buildPaginationFooter() {
    final total = _data?.total ?? 0;
    final totalPages = _data?.totalPages ?? 1;
    final startItem =
        total == 0 ? 0 : (_currentPage - 1) * _limit + 1;
    final endItem = math.min(_currentPage * _limit, total);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.lg,
        vertical: AppDimens.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Showing $startItem–$endItem of $total',
            style: const TextStyle(
              fontSize: AppDimens.fontSm,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: _currentPage > 1
                    ? () => _goToPage(_currentPage - 1)
                    : null,
                tooltip: 'Previous page',
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.smMd,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  '$_currentPage / $totalPages',
                  style: const TextStyle(
                    fontSize: AppDimens.fontSm,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: _currentPage < totalPages
                    ? () => _goToPage(_currentPage + 1)
                    : null,
                tooltip: 'Next page',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. MOBILE BOTTOM SHEET CONTENT (SCROLL-BASED INFINITE PAGINATION)
// ─────────────────────────────────────────────────────────────────────────────
class WalletRewardsBottomSheetContent extends ConsumerStatefulWidget {
  final String program;
  final VoidCallback onClose;

  const WalletRewardsBottomSheetContent({
    super.key,
    required this.program,
    required this.onClose,
  });

  @override
  ConsumerState<WalletRewardsBottomSheetContent> createState() =>
      _WalletRewardsBottomSheetContentState();
}

class _WalletRewardsBottomSheetContentState
    extends ConsumerState<WalletRewardsBottomSheetContent> {
  final ScrollController _scrollController = ScrollController();
  final List<WalletRewardItem> _items = [];
  int _currentPage = 1;
  int _totalPages = 1;
  int _total = 0;
  final int _limit = 10;

  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String? _selectedStatus;
  String? _selectedRewardType;
  DateTimeRange? _selectedDateRange;

  List<({String key, String label})> get _statusOptions {
    final isProvider = widget.program.toLowerCase() == 'provider';
    if (isProvider) {
      return const [
        (key: '--', label: 'All Statuses'),
        (key: 'pending', label: 'Pending'),
        (key: 'on_hold', label: 'On Hold'),
        (key: 'available', label: 'Withdrawable'),
        (key: 'withdrawn', label: 'Withdrawn'),
        (key: 'cancelled', label: 'Cancelled'),
        (key: 'reversed', label: 'Reversed'),
        (key: 'rejected', label: 'Rejected'),
      ];
    } else {
      return const [
        (key: '--', label: 'All Statuses'),
        (key: 'pending', label: 'Pending'),
        (key: 'on_hold', label: 'On Hold'),
        (key: 'available', label: 'Available'),
        (key: 'redeemed', label: 'Redeemed'),
        (key: 'cancelled', label: 'Cancelled'),
        (key: 'reversed', label: 'Reversed'),
        (key: 'rejected', label: 'Rejected'),
      ];
    }
  }

  List<({String key, String label})> get _rewardTypeOptions {
    final isProvider = widget.program.toLowerCase() == 'provider';
    if (isProvider) {
      return const [
        (key: '--', label: 'All Reward Types'),
        (key: 'provider_registration_reward', label: 'Registration Reward'),
        (key: 'provider_referral_reward', label: 'Referral Reward'),
      ];
    } else {
      return const [
        (key: '--', label: 'All Cashback Types'),
        (key: 'seeker_first_task_cashback', label: 'Registration Cashback'),
        (key: 'seeker_referral_cashback', label: 'Referral Cashback'),
      ];
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchFirstPage();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 150) {
      if (!_isLoading && !_isLoadingMore && _currentPage < _totalPages) {
        _loadMore();
      }
    }
  }

  Future<void> _fetchFirstPage() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _currentPage = 1;
      _items.clear();
    });

    try {
      String? fromParam;
      String? toParam;
      if (_selectedDateRange != null) {
        final start = _selectedDateRange!.start;
        final end = _selectedDateRange!.end;
        fromParam = DateTime.utc(start.year, start.month, start.day, 0, 0, 0).toIso8601String();
        toParam = DateTime.utc(end.year, end.month, end.day, 23, 59, 59, 999).toIso8601String();
      }

      final repo = ref.read(referralRepositoryProvider);
      final res = await repo.fetchWalletRewards(
        page: 1,
        limit: _limit,
        program: widget.program,
        status: _selectedStatus == '--' ? null : _selectedStatus,
        rewardType: _selectedRewardType == '--' ? null : _selectedRewardType,
        from: fromParam,
        to: toParam,
      );

      if (!mounted) return;

      if (res.success) {
        setState(() {
          _items.addAll(res.data.items);
          _total = res.data.total;
          _totalPages = res.data.totalPages;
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

  Future<void> _loadMore() async {
    setState(() => _isLoadingMore = true);
    try {
      final nextPage = _currentPage + 1;
      String? fromParam;
      String? toParam;
      if (_selectedDateRange != null) {
        final start = _selectedDateRange!.start;
        final end = _selectedDateRange!.end;
        fromParam = DateTime.utc(start.year, start.month, start.day, 0, 0, 0).toIso8601String();
        toParam = DateTime.utc(end.year, end.month, end.day, 23, 59, 59, 999).toIso8601String();
      }

      final repo = ref.read(referralRepositoryProvider);
      final res = await repo.fetchWalletRewards(
        page: nextPage,
        limit: _limit,
        program: widget.program,
        status: _selectedStatus == '--' ? null : _selectedStatus,
        rewardType: _selectedRewardType == '--' ? null : _selectedRewardType,
        from: fromParam,
        to: toParam,
      );

      if (!mounted) return;

      if (res.success) {
        setState(() {
          _currentPage = nextPage;
          _items.addAll(res.data.items);
          _totalPages = res.data.totalPages;
          _isLoadingMore = false;
        });
      } else {
        setState(() => _isLoadingMore = false);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  void _fetchData() => _fetchFirstPage();

  @override
  Widget build(BuildContext context) {
    final isProvider = widget.program.toLowerCase() == 'provider';
    final sheetTitle = isProvider ? 'Reward History' : 'Cashback & Rewards';

    return Column(
      children: [
        // ── Drag Handle ───────────────────────────────────────────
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

        // ── Header Bar ───────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.md,
            vertical: AppDimens.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sheetTitle,
                      style: const TextStyle(
                        fontSize: AppDimens.fontLg,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Total $_total reward${_total == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: AppDimens.fontXs,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: widget.onClose,
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.cardBorder),

        // ── Filter Controls ──────────────────────────────────────
        Padding(
          padding: const EdgeInsets.all(AppDimens.md),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildFilterDropdown(
                      value: _selectedRewardType ?? '--',
                      items: _rewardTypeOptions,
                      onChanged: (val) {
                        _selectedRewardType = val;
                        _fetchFirstPage();
                      },
                    ),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  Expanded(
                    child: _buildFilterDropdown(
                      value: _selectedStatus ?? '--',
                      items: _statusOptions,
                      onChanged: (val) {
                        _selectedStatus = val;
                        _fetchFirstPage();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.sm),
              SizedBox(
                width: double.infinity,
                child: _buildWebDateButton(),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.cardBorder),

        // ── List View with Scroll Pagination ─────────────────────
        Expanded(
          child: _buildBody(),
        ),
      ],
    );
  }

  Widget _buildFilterDropdown({
    required String value,
    required List<({String key, String label})> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.sm, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          style: const TextStyle(
            fontSize: AppDimens.fontXs,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          items: items.map((opt) {
            return DropdownMenuItem(
              value: opt.key,
              child: Text(
                opt.label,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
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
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.smMd),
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
              size: 16,
              color: hasDate ? AppColors.primaryDark : AppColors.textSecondary,
            ),
            const SizedBox(width: AppDimens.xs),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: AppDimens.fontXs,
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
                  padding: const EdgeInsets.only(left: 2),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Color(0xFFD1FAE5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 12,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              )
            else
              const Icon(
                Icons.arrow_drop_down_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showWebDateFilterDialog() async {
    final result = await showDialog<WebDateRangeResult>(
      context: context,
      barrierColor: const Color(0x33000000),
      builder: (context) => WebDateRangeDialog(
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

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.error,
                size: 32,
              ),
              const SizedBox(height: AppDimens.sm),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.error),
              ),
              const SizedBox(height: AppDimens.sm),
              OutlinedButton.icon(
                onPressed: _fetchFirstPage,
                icon: const Icon(Icons.refresh, size: 14),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppDimens.xl),
          child: Text(
            'No records found for this filter.',
            style: TextStyle(
              fontSize: AppDimens.fontSm,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.all(AppDimens.md),
      itemCount: _items.length + (_isLoadingMore ? 1 : 0),
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: AppColors.cardBorder),
      itemBuilder: (context, index) {
        if (index >= _items.length) {
          return const Padding(
            padding: EdgeInsets.all(AppDimens.md),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          );
        }
        return RewardItemTile(
          item: _items[index],
          isMobile: true,
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. REUSABLE REWARD TILE WIDGET
// ─────────────────────────────────────────────────────────────────────────────
class RewardItemTile extends StatelessWidget {
  final WalletRewardItem item;
  final bool isMobile;

  const RewardItemTile({
    super.key,
    required this.item,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final isRegistration = item.isRegistration;
    final isAvailable = item.isAvailable;
    final isOnHold = item.isOnHold;
    final hasReason =
        item.statusReason != null && item.statusReason!.trim().isNotEmpty;
    final cleanDesc = item.cleanDescription;
    final hasDescription = cleanDesc != null && cleanDesc.isNotEmpty;
    final createdDateStr = item.createdAt != null
        ? dateFormat.format(item.createdAt!)
        : '—';

    final statusBg = item.statusBackgroundColor;
    final statusFg = item.statusColor;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.smMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(AppDimens.sm),
            decoration: BoxDecoration(
              color: isAvailable
                  ? const Color(0xFFF3E8FF)
                  : (isOnHold
                      ? const Color(0xFFFFF7ED)
                      : const Color(0xFFFFFBEB)),
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: Icon(
              isRegistration
                  ? Icons.card_giftcard_rounded
                  : Icons.people_alt_rounded,
              color: isAvailable
                  ? const Color(0xFF8E24AA)
                  : (isOnHold
                      ? const Color(0xFFC2410C)
                      : AppColors.warning),
              size: 20,
            ),
          ),
          const SizedBox(width: AppDimens.md),

          // Title, Description/Reason, Time
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.displayTitle,
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (hasDescription) ...[
                  const SizedBox(height: 2),
                  Text(
                    cleanDesc,
                    style: const TextStyle(
                      fontSize: AppDimens.fontSm,
                      color: AppColors.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ],
                if (hasReason) ...[
                  const SizedBox(height: 4),
                  _buildStatusReasonBox(item.statusReason!),
                ],
                const SizedBox(height: 4),
                Text(
                  createdDateStr,
                  style: const TextStyle(
                    fontSize: AppDimens.fontXs,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimens.md),

          // Amount & Status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '+\$${item.amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  fontWeight: FontWeight.bold,
                  color: item.amountColor,
                ),
              ),
              const SizedBox(height: 6),
              _buildStatusPill(
                label: item.statusDisplayLabel,
                bg: statusBg,
                fg: statusFg,
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _buildStatusPill({
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.smMd,
        vertical: AppDimens.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: AppDimens.fontXs,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  static Widget _buildStatusReasonBox(String reason) {
    final cleanedReason = reason.replaceAll('_', ' ').trim();
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        border: Border.all(color: const Color(0xFFFED7AA)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 13,
            color: Color(0xFFC2410C),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              cleanedReason,
              style: const TextStyle(
                fontSize: AppDimens.fontXs,
                color: Color(0xFFC2410C),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
