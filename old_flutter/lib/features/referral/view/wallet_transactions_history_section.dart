import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/wallet_transactions_models.dart';
import 'package:service_marketplace_au_frontend/features/referral/view/referred_users_modal.dart';
import 'package:service_marketplace_au_frontend/features/referral/viewmodel/wallet_transactions_provider.dart';

/// Opens the full transactions modal dialog on Web or Bottom Sheet on Mobile.
Future<void> showAllWalletTransactions(
  BuildContext context, {
  required String walletType,
}) {
  final screenWidth = MediaQuery.of(context).size.width;
  if (screenWidth < 650) {
    return showWalletTransactionsBottomSheet(context, walletType: walletType);
  } else {
    return showWalletTransactionsDialog(context, walletType: walletType);
  }
}

/// Web Modal Dialog for Transaction History (inspired by Rewards Dialog & Referred Providers).
Future<void> showWalletTransactionsDialog(
  BuildContext context, {
  required String walletType,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820, maxHeight: 780),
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
          child: WalletTransactionsDialogContent(
            walletType: walletType,
            onClose: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    ),
  );
}

/// Mobile Bottom Sheet for Transaction History with scroll-based infinite pagination.
Future<void> showWalletTransactionsBottomSheet(
  BuildContext context, {
  required String walletType,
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
        child: WalletTransactionsBottomSheetContent(
          walletType: walletType,
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. INLINE SECTION (MAIN PAGE CARD - 1ST 5 ITEMS PREVIEW)
// ─────────────────────────────────────────────────────────────────────────────
class WalletTransactionsHistorySection extends ConsumerWidget {
  final String walletType; // 'provider_rewards' or 'seeker_cashback'
  final bool isMobile;
  final Widget? headerWidget;

  const WalletTransactionsHistorySection({
    super.key,
    required this.walletType,
    required this.isMobile,
    this.headerWidget,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = WalletTransactionsQuery(
      walletType: walletType,
      page: 1,
      limit: 5,
    );
    final asyncData = ref.watch(walletTransactionsProvider(query));
    final isProvider = walletType == 'provider_rewards';
    final cardTitle =
        isProvider ? 'Ledger Transactions' : 'Cashback Ledger';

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
          child: asyncData.when(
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
                    'Failed to load transactions: $err',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: AppDimens.fontSm,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.md),
                  OutlinedButton.icon(
                    onPressed: () =>
                        ref.invalidate(walletTransactionsProvider(query)),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
            data: (response) {
              final items = response.data?.items ?? [];
              final total = response.data?.total ?? 0;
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
                            onPressed: () => showAllWalletTransactions(
                              context,
                              walletType: walletType,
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
                            'No transactions found',
                            style: TextStyle(
                              fontSize: AppDimens.fontMd,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Transactions will appear here when balance activities occur.',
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
                      TransactionItemTile(
                        item: previewItems[i],
                        isMobile: isMobile,
                      ),
                    ],
                    if (total > 5) ...[
                      const Divider(height: 1, color: AppColors.cardBorder),
                      InkWell(
                        onTap: () => showAllWalletTransactions(
                          context,
                          walletType: walletType,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppDimens.md),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View all $total transactions',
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
// 2. WEB MODAL DIALOG CONTENT
// ─────────────────────────────────────────────────────────────────────────────
class WalletTransactionsDialogContent extends ConsumerStatefulWidget {
  final String walletType;
  final VoidCallback onClose;

  const WalletTransactionsDialogContent({
    super.key,
    required this.walletType,
    required this.onClose,
  });

  @override
  ConsumerState<WalletTransactionsDialogContent> createState() =>
      _WalletTransactionsDialogContentState();
}

class _WalletTransactionsDialogContentState
    extends ConsumerState<WalletTransactionsDialogContent> {
  int _currentPage = 1;
  final int _limit = 10;
  String? _selectedTransactionType;
  DateTimeRange? _selectedDateRange;

  bool _isLoading = true;
  String? _errorMessage;
  WalletTransactionsData? _data;

  List<({String key, String label})> get _transactionTypeOptions {
    final isProvider = widget.walletType == 'provider_rewards';
    if (isProvider) {
      return const [
        (key: '--', label: 'All Transaction Types'),
        (key: 'registration_reward', label: 'Registration Reward'),
        (key: 'provider_referral_reward', label: 'Referral Reward'),
        (key: 'provider_withdrawal', label: 'Provider Withdrawal'),
        (key: 'reward_activation', label: 'Reward Activation'),
        (key: 'reward_reversal', label: 'Reward Reversal'),
        (key: 'refund_adjustment', label: 'Refund Adjustment'),
        (key: 'admin_adjustment', label: 'Admin Adjustment'),
      ];
    } else {
      return const [
        (key: '--', label: 'All Transaction Types'),
        (key: 'seeker_first_task_cashback', label: 'First Task Cashback'),
        (key: 'seeker_referral_cashback', label: 'Referral Cashback'),
        (key: 'cashback_reservation', label: 'Cashback Reservation'),
        (key: 'cashback_reservation_release', label: 'Reservation Release'),
        (key: 'cashback_redemption', label: 'Cashback Redemption'),
        (key: 'reward_activation', label: 'Reward Activation'),
        (key: 'reward_reversal', label: 'Reward Reversal'),
        (key: 'refund_adjustment', label: 'Refund Adjustment'),
        (key: 'admin_adjustment', label: 'Admin Adjustment'),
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
      final res = await repo.fetchWalletTransactions(
        page: _currentPage,
        limit: _limit,
        walletType: widget.walletType,
        transactionType: _selectedTransactionType == '--'
            ? null
            : _selectedTransactionType,
        from: fromParam,
        to: toParam,
      );

      if (!mounted) return;

      if (res.success && res.data != null) {
        setState(() {
          _data = res.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = res.message.isNotEmpty
              ? res.message
              : 'Failed to load transactions';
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
    final isProvider = widget.walletType == 'provider_rewards';
    final dialogTitle = isProvider
        ? 'Wallet Ledger Transactions'
        : 'Cashback Ledger Transactions';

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
                        'Total ${_data!.total} transaction${_data!.total == 1 ? '' : 's'} found',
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
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.md,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedTransactionType ?? '--',
                      isExpanded: true,
                      style: const TextStyle(
                        fontSize: AppDimens.fontSm,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      items: _transactionTypeOptions.map((opt) {
                        return DropdownMenuItem(
                          value: opt.key,
                          child: Text(
                            opt.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedTransactionType = val;
                          _currentPage = 1;
                        });
                        _fetchData();
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              _buildWebDateButton(),
              const SizedBox(width: AppDimens.xs),
              IconButton(
                tooltip: 'Refresh',
                onPressed: _fetchData,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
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
            'No transactions match this filter.',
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
        return TransactionItemTile(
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
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. MOBILE BOTTOM SHEET CONTENT (SCROLL-BASED INFINITE PAGINATION)
// ─────────────────────────────────────────────────────────────────────────────
class WalletTransactionsBottomSheetContent extends ConsumerStatefulWidget {
  final String walletType;
  final VoidCallback onClose;

  const WalletTransactionsBottomSheetContent({
    super.key,
    required this.walletType,
    required this.onClose,
  });

  @override
  ConsumerState<WalletTransactionsBottomSheetContent> createState() =>
      _WalletTransactionsBottomSheetContentState();
}

class _WalletTransactionsBottomSheetContentState
    extends ConsumerState<WalletTransactionsBottomSheetContent> {
  final ScrollController _scrollController = ScrollController();
  final List<WalletTransactionItem> _items = [];
  int _currentPage = 1;
  int _totalPages = 1;
  int _total = 0;
  final int _limit = 10;

  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String? _selectedTransactionType;
  DateTimeRange? _selectedDateRange;

  List<({String key, String label})> get _transactionTypeOptions {
    final isProvider = widget.walletType == 'provider_rewards';
    if (isProvider) {
      return const [
        (key: '--', label: 'All Transaction Types'),
        (key: 'registration_reward', label: 'Registration Reward'),
        (key: 'provider_referral_reward', label: 'Referral Reward'),
        (key: 'provider_withdrawal', label: 'Provider Withdrawal'),
        (key: 'reward_activation', label: 'Reward Activation'),
        (key: 'reward_reversal', label: 'Reward Reversal'),
        (key: 'refund_adjustment', label: 'Refund Adjustment'),
        (key: 'admin_adjustment', label: 'Admin Adjustment'),
      ];
    } else {
      return const [
        (key: '--', label: 'All Transaction Types'),
        (key: 'seeker_first_task_cashback', label: 'First Task Cashback'),
        (key: 'seeker_referral_cashback', label: 'Referral Cashback'),
        (key: 'cashback_reservation', label: 'Cashback Reservation'),
        (key: 'cashback_reservation_release', label: 'Reservation Release'),
        (key: 'cashback_redemption', label: 'Cashback Redemption'),
        (key: 'reward_activation', label: 'Reward Activation'),
        (key: 'reward_reversal', label: 'Reward Reversal'),
        (key: 'refund_adjustment', label: 'Refund Adjustment'),
        (key: 'admin_adjustment', label: 'Admin Adjustment'),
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
      final res = await repo.fetchWalletTransactions(
        page: 1,
        limit: _limit,
        walletType: widget.walletType,
        transactionType: _selectedTransactionType == '--'
            ? null
            : _selectedTransactionType,
        from: fromParam,
        to: toParam,
      );

      if (!mounted) return;

      if (res.success && res.data != null) {
        setState(() {
          _items.addAll(res.data!.items);
          _total = res.data!.total;
          _totalPages = res.data!.totalPages;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = res.message.isNotEmpty
              ? res.message
              : 'Failed to load transactions';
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
      final res = await repo.fetchWalletTransactions(
        page: nextPage,
        limit: _limit,
        walletType: widget.walletType,
        transactionType: _selectedTransactionType == '--'
            ? null
            : _selectedTransactionType,
        from: fromParam,
        to: toParam,
      );

      if (!mounted) return;

      if (res.success && res.data != null) {
        setState(() {
          _items.addAll(res.data!.items);
          _currentPage = nextPage;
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

  @override
  Widget build(BuildContext context) {
    final isProvider = widget.walletType == 'provider_rewards';
    final sheetTitle = isProvider
        ? 'Wallet Ledger Transactions'
        : 'Cashback Ledger Transactions';

    return Column(
      children: [
        // ── Drag Handle ──────────────────────────────────────────
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: AppDimens.sm, bottom: 4),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(AppDimens.radiusFull),
            ),
          ),
        ),

        // ── Header Bar ──────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.lg,
            AppDimens.sm,
            AppDimens.md,
            AppDimens.xs,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$_total transaction${_total == 1 ? '' : 's'}',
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
                icon: const Icon(Icons.close_rounded, size: 22),
                tooltip: 'Close',
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.cardBorder),

        // ── Filter Dropdown & Date ─────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.md,
            vertical: AppDimens.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.md,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedTransactionType ?? '--',
                      isExpanded: true,
                      style: const TextStyle(
                        fontSize: AppDimens.fontSm,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      items: _transactionTypeOptions.map((opt) {
                        return DropdownMenuItem(
                          value: opt.key,
                          child: Text(
                            opt.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _selectedTransactionType = val);
                        _fetchFirstPage();
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              _buildWebDateButton(),
              const SizedBox(width: AppDimens.xs),
              IconButton(
                tooltip: 'Refresh',
                onPressed: _fetchFirstPage,
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.cardBorder),

        // ── List View with Scroll Pagination ────────────────────
        Expanded(
          child: _buildList(),
        ),
      ],
    );
  }

  Widget _buildList() {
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
                onPressed: _fetchFirstPage,
                icon: const Icon(Icons.refresh, size: 16),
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
          padding: EdgeInsets.all(AppDimens.xl2),
          child: Text(
            'No transactions match this filter.',
            style: TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.sm,
        vertical: AppDimens.sm,
      ),
      itemCount: _items.length + (_isLoadingMore ? 1 : 0),
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: AppColors.cardBorder),
      itemBuilder: (context, index) {
        if (index == _items.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppDimens.md),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          );
        }

        return TransactionItemTile(
          item: _items[index],
          isMobile: true,
        );
      },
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
                  _fetchFirstPage();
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
      _fetchFirstPage();
    } else if (result.range != null) {
      setState(() {
        _selectedDateRange = result.range;
        _currentPage = 1;
      });
      _fetchFirstPage();
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. TRANSACTION ITEM TILE (INSPIRED BY REWARD ITEM TILE)
// ─────────────────────────────────────────────────────────────────────────────
class TransactionItemTile extends StatelessWidget {
  final WalletTransactionItem item;
  final bool isMobile;

  const TransactionItemTile({
    super.key,
    required this.item,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    DateTime? dt;
    try {
      dt = DateTime.parse(item.createdAt).toLocal();
    } catch (_) {}
    final dateStr = dt != null
        ? DateFormat('dd MMM yyyy, HH:mm').format(dt)
        : item.createdAt;

    final isReserved = item.isReserved;
    final isCredit = item.isCredit;
    final cleanDesc = item.cleanDescription;
    final hasDescription = cleanDesc != null && cleanDesc.isNotEmpty;

    final Color iconBg;
    final Color iconColor;
    final IconData iconData;
    if (isReserved) {
      iconBg = const Color(0xFFFEF9C3);
      iconColor = const Color(0xFFCA8A04);
      iconData = Icons.lock_clock_outlined;
    } else if (isCredit) {
      iconBg = const Color(0xFFE8F5E9);
      iconColor = const Color(0xFF16A34A);
      iconData = Icons.arrow_downward_rounded;
    } else {
      iconBg = const Color(0xFFFEE2E2);
      iconColor = const Color(0xFFDC2626);
      iconData = Icons.arrow_upward_rounded;
    }

    final statusLabel = item.userFriendlyStatus;
    final statusBg = item.userFriendlyStatusBgColor;
    final statusFg = item.userFriendlyStatusColor;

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
              color: iconBg,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: Icon(iconData, color: iconColor, size: 20),
          ),
          const SizedBox(width: AppDimens.md),

          // Title, Description, Time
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
                const SizedBox(height: 4),
                Text(
                  dateStr,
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
                item.formattedAmount,
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  fontWeight: FontWeight.bold,
                  color: item.amountColor,
                ),
              ),
              if (statusLabel.isNotEmpty) ...[
                const SizedBox(height: 6),
                _buildPill(
                  label: statusLabel,
                  bg: statusBg,
                  fg: statusFg,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPill({
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
