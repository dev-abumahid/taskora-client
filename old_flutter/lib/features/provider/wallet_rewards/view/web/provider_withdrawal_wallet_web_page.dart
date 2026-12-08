import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/widget/pagination_controller_widget.dart';
import 'package:service_marketplace_au_frontend/features/provider/wallet_rewards/data/provider_withdrawal_repository.dart';
import 'package:service_marketplace_au_frontend/features/provider/wallet_rewards/model/provider_withdrawal_model.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/referral_summary_models.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class ProviderWithdrawalWalletWebPage extends ConsumerStatefulWidget {
  const ProviderWithdrawalWalletWebPage({super.key});

  @override
  ConsumerState<ProviderWithdrawalWalletWebPage> createState() =>
      _ProviderWithdrawalWalletWebPageState();
}

class _ProviderWithdrawalWalletWebPageState
    extends ConsumerState<ProviderWithdrawalWalletWebPage> {
  int _currentPage = 1;

  void _openWithdrawModal(BuildContext context, WalletSummaryData wallet) {
    showDialog(
      context: context,
      builder: (ctx) => _WithdrawDialog(
        wallet: wallet,
        onSuccess: () {
          ref.invalidate(walletSummaryProvider);
          ref.invalidate(providerWithdrawalsProvider(_currentPage));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final walletSummaryAsync = ref.watch(walletSummaryProvider);
    final withdrawalsAsync = ref.watch(providerWithdrawalsProvider(_currentPage));

    // Wait for all APIs to complete before rendering page data
    final isInitialLoading = (walletSummaryAsync.isLoading && !walletSummaryAsync.hasValue) ||
        (withdrawalsAsync.isLoading && !withdrawalsAsync.hasValue);

    if (isInitialLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryNew),
        ),
      );
    }

    final wallet = walletSummaryAsync.value ?? const WalletSummaryData();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 800;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.pageHPadding,
              vertical: AppDimens.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const PageBar(title: 'Provider Wallet'),
                    IconButton(
                      tooltip: 'Refresh',
                      icon: const Icon(Icons.refresh_rounded),
                      onPressed: () {
                        ref.invalidate(walletSummaryProvider);
                        ref.invalidate(providerWithdrawalsProvider(_currentPage));
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.lg),

                // ── Balance Summary Cards ──
                _buildSummaryCards(context, wallet, isNarrow),
                const SizedBox(height: AppDimens.xl),

                // ── Withdrawals History Section ──
                _buildWithdrawalsHistorySection(context, withdrawalsAsync),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(
    BuildContext context,
    WalletSummaryData wallet,
    bool isNarrow,
  ) {
    final availableCard = Container(
      padding: const EdgeInsets.all(AppDimens.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(
          color: AppColors.primaryNew.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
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
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: AppColors.primaryNew,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  const Text(
                    'Available Balance',
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: wallet.withdrawalEnabled
                      ? AppColors.primaryLight
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  wallet.withdrawalEnabled
                      ? 'Withdrawable'
                      : 'Withdrawal Disabled',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: wallet.withdrawalEnabled
                        ? AppColors.primaryNew
                        : const Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.md),
          Text(
            '\$${wallet.availableBalance.toStringAsFixed(2)} ${wallet.currency}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryNew,
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            'Min. withdrawal: \$${wallet.minimumWithdrawalAmount.toStringAsFixed(2)} ${wallet.currency}',
            style: const TextStyle(
              fontSize: AppDimens.fontXs,
              color: AppColors.textSecondary,
            ),
          ),
          if (!wallet.withdrawalEnabled) ...[
            const SizedBox(height: AppDimens.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: const [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: Color(0xFFD97706),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Withdrawals are currently disabled by the administration.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppDimens.md),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              label: 'Withdraw Funds',
              height: 40,
              color: wallet.withdrawalEnabled
                  ? AppColors.primaryNew
                  : Colors.grey[400],
              onPressed: !wallet.withdrawalEnabled
                  ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Withdrawals are currently disabled by the administration.',
                          ),
                          backgroundColor: Color(0xFFD97706),
                        ),
                      );
                    }
                  : wallet.availableBalance >= wallet.minimumWithdrawalAmount
                      ? () => _openWithdrawModal(context, wallet)
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                wallet.availableBalance <= 0
                                    ? 'No available balance to withdraw.'
                                    : 'Available balance is below minimum withdrawal amount (\$${wallet.minimumWithdrawalAmount.toStringAsFixed(2)}).',
                              ),
                              backgroundColor: AppColors.warning,
                            ),
                          );
                        },
            ),
          ),
        ],
      ),
    );

    final withdrawnCard = Container(
      padding: const EdgeInsets.all(AppDimens.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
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
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.primaryNew,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  const Text(
                    'Total Withdrawn',
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Lifetime',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryNew,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.md),
          Text(
            '\$${wallet.withdrawnTotal.toStringAsFixed(2)} ${wallet.currency}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          const Text(
            'Total payout received into payout bank.',
            style: TextStyle(
              fontSize: AppDimens.fontXs,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: const [
                Icon(
                  Icons.verified_user_outlined,
                  size: 16,
                  color: AppColors.primaryNew,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Transferred securely to your payout bank via Stripe',
                    style: TextStyle(
                      fontSize: AppDimens.fontXs,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (isNarrow) {
      return Column(
        children: [
          availableCard,
          const SizedBox(height: AppDimens.md),
          withdrawnCard,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 1, child: availableCard),
        const SizedBox(width: AppDimens.lg),
        Expanded(flex: 1, child: withdrawnCard),
      ],
    );
  }

  Widget _buildWithdrawalsHistorySection(
    BuildContext context,
    AsyncValue<ProviderWithdrawalsData> withdrawalsAsync,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(AppDimens.lg),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Withdrawal History',
                      style: TextStyle(
                        fontSize: AppDimens.fontLg,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    withdrawalsAsync.when(
                      data: (d) => Text(
                        'Total ${d.total} withdrawal requests',
                        style: const TextStyle(
                          fontSize: AppDimens.fontSm,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      loading: () => const SizedBox(),
                      error: (_, __) => const SizedBox(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),

          // Content
          withdrawalsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Padding(
              padding: const EdgeInsets.all(AppDimens.xl),
              child: Center(
                child: Text(
                  'Failed to load withdrawal history: $err',
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            ),
            data: (data) {
              if (data.items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF3F4F6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.receipt_long_rounded,
                            size: 40,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppDimens.md),
                        const Text(
                          'No withdrawal records found',
                          style: TextStyle(
                            fontSize: AppDimens.fontMd,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'When you request a payout from your available balance, it will appear here.',
                          style: TextStyle(
                            fontSize: AppDimens.fontSm,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const minWidth = 850.0;
                      final tableWidth = constraints.maxWidth > minWidth
                          ? constraints.maxWidth
                          : minWidth;

                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: tableWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // ── Header Row ──
                              Container(
                                color: const Color(0xFFF9FAFB),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDimens.lg,
                                  vertical: 14,
                                ),
                                child: const Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text('DATE & TIME', style: _colStyle),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text('AMOUNT', style: _colStyle),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text('STATUS', style: _colStyle),
                                    ),
                                    Expanded(
                                      flex: 4,
                                      child: Text('TRANSFER ID', style: _colStyle),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text('ID', style: _colStyle),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1, color: AppColors.divider),

                              // ── Data Rows ──
                              ...data.items.map((item) {
                                return Container(
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: AppColors.divider,
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimens.lg,
                                    vertical: 14,
                                  ),
                                  child: Row(
                                    children: [
                                      // Date & Time
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          item.formattedDate,
                                          style: const TextStyle(
                                            fontSize: AppDimens.fontSm,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      // Amount
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          item.formattedAmount,
                                          style: const TextStyle(
                                            fontSize: AppDimens.fontSmMd,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      // Status
                                      Expanded(
                                        flex: 2,
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: item.statusBgColor,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              item.userFriendlyStatus,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: item.statusColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      // Transfer ID
                                      Expanded(
                                        flex: 4,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                item.stripeTransferId ?? '—',
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: AppDimens.fontSm,
                                                  color: AppColors.textSecondary,
                                                  fontFamily: 'monospace',
                                                ),
                                              ),
                                            ),
                                            if (item.stripeTransferId != null &&
                                                item.stripeTransferId!.isNotEmpty) ...[
                                              const SizedBox(width: 4),
                                              IconButton(
                                                icon: const Icon(Icons.copy, size: 14),
                                                tooltip: 'Copy Transfer ID',
                                                splashRadius: 16,
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(),
                                                onPressed: () {
                                                  Clipboard.setData(
                                                    ClipboardData(text: item.stripeTransferId!),
                                                  );
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(
                                                      content: Text('Transfer ID copied!'),
                                                      duration: Duration(seconds: 1),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      // Request ID
                                      Expanded(
                                        flex: 2,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              item.id.length > 8
                                                  ? '${item.id.substring(0, 8)}...'
                                                  : item.id,
                                              style: const TextStyle(
                                                fontSize: AppDimens.fontXs,
                                                color: AppColors.textSecondary,
                                                fontFamily: 'monospace',
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            IconButton(
                                              icon: const Icon(Icons.copy, size: 14),
                                              tooltip: 'Copy ID',
                                              splashRadius: 16,
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(),
                                              onPressed: () {
                                                Clipboard.setData(
                                                  ClipboardData(text: item.id),
                                                );
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(
                                                    content: Text('ID copied!'),
                                                    duration: Duration(seconds: 1),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // ── Pagination Controls ──
                  if (data.total > 0) ...[
                    const Divider(height: 1, color: AppColors.divider),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.lg,
                        vertical: AppDimens.md,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Showing ${data.items.length} of ${data.total} records (Page $_currentPage of ${data.totalPages})',
                            style: const TextStyle(
                              fontSize: AppDimens.fontSm,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          PaginationControls(
                            currentPage: _currentPage,
                            totalPages: data.totalPages,
                            onPageSelected: (page) {
                              setState(() => _currentPage = page);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  static const _colStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.bold,
    color: AppColors.textSecondary,
    letterSpacing: 0.5,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// WITHDRAW DIALOG MODAL
// ─────────────────────────────────────────────────────────────────────────────
class _WithdrawDialog extends ConsumerStatefulWidget {
  final WalletSummaryData wallet;
  final VoidCallback onSuccess;

  const _WithdrawDialog({
    required this.wallet,
    required this.onSuccess,
  });

  @override
  ConsumerState<_WithdrawDialog> createState() => _WithdrawDialogState();
}

class _WithdrawDialogState extends ConsumerState<_WithdrawDialog> {
  final TextEditingController _amountController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _setMax() {
    _amountController.text = widget.wallet.availableBalance.toStringAsFixed(2);
    setState(() => _errorMessage = null);
  }

  Future<void> _submit() async {
    if (_isLoading) return;

    if (!widget.wallet.withdrawalEnabled) {
      setState(() =>
          _errorMessage = 'Withdrawals are currently disabled by the administration.');
      return;
    }

    final amountText = _amountController.text.trim();
    final amount = double.tryParse(amountText);

    if (amount == null || amount <= 0) {
      setState(() => _errorMessage = 'Please enter a valid amount.');
      return;
    }

    if (amount < widget.wallet.minimumWithdrawalAmount) {
      setState(() {
        _errorMessage =
            'Minimum withdrawal is \$${widget.wallet.minimumWithdrawalAmount.toStringAsFixed(2)} ${widget.wallet.currency}.';
      });
      return;
    }

    if (amount > widget.wallet.availableBalance) {
      setState(() {
        _errorMessage =
            'Amount exceeds available balance of \$${widget.wallet.availableBalance.toStringAsFixed(2)} ${widget.wallet.currency}.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(providerWithdrawalRepositoryProvider);
      final res = await repo.requestWithdrawal(amount: amount);

      if (!mounted) return;

      final successMsg = res['message']?.toString() ??
          'Withdrawal request of \$${amount.toStringAsFixed(2)} ${widget.wallet.currency} submitted successfully!';

      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMsg),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );

      widget.onSuccess();
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _errorMessage = msg;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final available = widget.wallet.availableBalance;
    final currency = widget.wallet.currency;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.arrow_upward_rounded,
                          color: AppColors.primaryNew,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppDimens.sm),
                      const Text(
                        'Withdraw Rewards',
                        style: TextStyle(
                          fontSize: AppDimens.fontLg,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.md),

              // Available Balance Pill
              Container(
                padding: const EdgeInsets.all(AppDimens.md),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Available for Withdrawal:',
                      style: TextStyle(
                        fontSize: AppDimens.fontSm,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '\$${available.toStringAsFixed(2)} $currency',
                      style: const TextStyle(
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryNew,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.md),

              // Input Amount
              const Text(
                'Withdrawal Amount',
                style: TextStyle(
                  fontSize: AppDimens.fontSm,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}'),
                        ),
                      ],
                      decoration: InputDecoration(
                        prefixText: '\$ ',
                        prefixStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        hintText: 'Enter amount (e.g. 50)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (_) {
                        if (_errorMessage != null) {
                          setState(() => _errorMessage = null);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primaryLight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                      ),
                    ),
                    onPressed: _setMax,
                    child: const Text(
                      'Max',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryNew,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.xs),
              Text(
                'Min. withdrawal is \$${widget.wallet.minimumWithdrawalAmount.toStringAsFixed(2)} $currency.',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),

              // Error Container
              if (_errorMessage != null) ...[
                const SizedBox(height: AppDimens.sm),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                    border: Border.all(color: const Color(0xFFF87171)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Color(0xFFDC2626),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF991B1B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppDimens.lg),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Cancel',
                      height: 44,
                      isOutlined: true,
                      textColor: AppColors.textPrimary,
                      borderSide: const BorderSide(
                        color: AppColors.cardBorder,
                        width: 1.2,
                      ),
                      onPressed: _isLoading
                          ? () {}
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: AppDimens.md),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Withdraw Now',
                      height: 44,
                      isLoading: _isLoading,
                      color: AppColors.primaryNew,
                      onPressed: () => _submit(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
