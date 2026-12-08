import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/referral/view/referred_users_modal.dart';
import 'package:service_marketplace_au_frontend/features/referral/view/wallet_rewards_history_section.dart';
import 'package:service_marketplace_au_frontend/features/referral/view/wallet_transactions_history_section.dart';
import 'package:service_marketplace_au_frontend/features/referral/viewmodel/referral_invite_helper.dart';
import 'package:service_marketplace_au_frontend/features/referral/viewmodel/referral_summary_provider.dart';
import 'package:service_marketplace_au_frontend/features/referral/viewmodel/referred_users_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/wallet_rewards/model/seeker_wallet_mock_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/wallet_rewards/model/seeker_wallet_model.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class SeekerWalletWebPage extends ConsumerStatefulWidget {
  const SeekerWalletWebPage({super.key});

  @override
  ConsumerState<SeekerWalletWebPage> createState() =>
      _SeekerWalletWebPageState();
}

class _SeekerWalletWebPageState extends ConsumerState<SeekerWalletWebPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final SeekerWalletSummary _summary = SeekerWalletMockData.summary;
  final ReferralInfo _referral = SeekerWalletMockData.referralInfo;

  // Email Invite Form Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  bool _isSendingEmail = false;
  String? _inviteError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard!'),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _getReferralMessage({
    String? referralCode,
    String? referralLink,
    num? reward,
  }) {
    final code = referralCode ?? _referral.referralCode;
    final link =
        referralLink ?? formatReferralLinkWithHash(_referral.referralLink);
    final rew = reward ?? 15;
    return '🎉 Join Taskora and get \$$rew cashback! Use my referral code $code when you sign up and complete your first task. Sign up here: $link';
  }

  Future<void> _shareViaWhatsApp({
    String? referralCode,
    String? referralLink,
    num? reward,
  }) async {
    final message = Uri.encodeComponent(
      _getReferralMessage(
        referralCode: referralCode,
        referralLink: referralLink,
        reward: reward,
      ),
    );
    final url = Uri.parse('https://wa.me/?text=$message');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      _copyToClipboard(
        _getReferralMessage(
          referralCode: referralCode,
          referralLink: referralLink,
          reward: reward,
        ),
        'Message',
      );
    }
  }

  Future<void> _shareViaMessenger([String? referralLink]) async {
    final link = referralLink ?? _referral.referralLink;
    await ReferralInviteHelper.shareViaMessenger(
      context: context,
      referralLink: link,
    );
  }

  Future<void> _shareViaSMS({
    String? referralCode,
    String? referralLink,
    num? reward,
  }) async {
    final message = Uri.encodeComponent(
      _getReferralMessage(
        referralCode: referralCode,
        referralLink: referralLink,
        reward: reward,
      ),
    );
    final url = Uri.parse('sms:?body=$message');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      _copyToClipboard(
        _getReferralMessage(
          referralCode: referralCode,
          referralLink: referralLink,
          reward: reward,
        ),
        'Message',
      );
    }
  }

  Future<void> _sendEmailInvitation() async {
    if (_isSendingEmail) return;
    setState(() {
      _isSendingEmail = true;
      _inviteError = null;
    });
    try {
      final result = await ReferralInviteHelper.sendInvite(
        context: context,
        ref: ref,
        email: _emailController.text,
        personalNote: _messageController.text,
      );
      if (!mounted) return;
      if (result.success) {
        _emailController.clear();
        _messageController.clear();
        FocusScope.of(context).unfocus();
      } else {
        setState(() => _inviteError = result.errorMessage);
      }
    } finally {
      if (mounted) {
        setState(() => _isSendingEmail = false);
      }
    }
  }

  Widget _buildLoadingView(bool isMobile) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? AppDimens.md : AppDimens.pageHPadding,
          vertical: AppDimens.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageBar(title: 'Rewards & Cashback Wallet'),
            const SizedBox(height: 120),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 44,
                    height: 44,
                    child: CircularProgressIndicator(
                      strokeWidth: 3.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.lg),
                  const Text(
                    'Loading rewards & wallet data...',
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(referralSummaryProvider);
    final progressAsync = ref.watch(referralProgressProvider);
    final walletAsync = ref.watch(walletSummaryProvider);

    final isLoading = summaryAsync.isLoading && summaryAsync.value == null;
    if (isLoading) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 650;
          return _buildLoadingView(isMobile);
        },
      );
    }

    final summary = summaryAsync.value ?? const ReferralSummaryData();
    final progress = progressAsync.value ?? summary.progress;
    final wallet = walletAsync.value ?? summary.wallet;
    final rules = summary.programRules;

    final referralCode = summary.referralCode.isNotEmpty
        ? summary.referralCode
        : _referral.referralCode;
    final referralLink = summary.shareLink.isNotEmpty
        ? summary.shareLink
        : _referral.referralLink;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 650;
          final isNarrow = constraints.maxWidth < 900;
          final isCompact = constraints.maxWidth < 750;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? AppDimens.md : AppDimens.pageHPadding,
              vertical: AppDimens.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageBar(title: 'Rewards & Referrals'),
                const SizedBox(height: AppDimens.lg),
                _buildRegistrationRewardProgressCard(
                  key: const ValueKey('seeker_reg_reward_card'),
                  progress: progress,
                  rules: rules,
                ),
                const SizedBox(height: AppDimens.lg),
                _buildReferralRewardCard(
                  key: const ValueKey('seeker_referral_reward_card'),
                  isMobile: isMobile,
                  wallet: wallet,
                  rules: rules,
                ),
                const SizedBox(height: AppDimens.lg),
                _buildTabBar(isCompact),
                const SizedBox(height: AppDimens.lg),
                AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, _) {
                    if (_tabController.index == 0) {
                      return _buildLedgerSection(isNarrow);
                    } else if (_tabController.index == 1) {
                      return WalletTransactionsHistorySection(
                        walletType: 'seeker_cashback',
                        isMobile: isNarrow,
                      );
                    } else {
                      return _buildReferralSection(
                        isNarrow: isNarrow,
                        isMobile: isMobile,
                        referralCode: referralCode,
                        referralLink: referralLink,
                        rules: rules,
                      );
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRegistrationRewardProgressCard({
    Key? key,
    required ReferralProgressData progress,
    required ProgramRules rules,
  }) {
    final regReward = rules.registrationReward > 0
        ? rules.registrationReward
        : _summary.registrationRewardAmount;
    final threshold = progress.minimum > 0
        ? progress.minimum
        : (rules.minimumTaskAmount > 0
              ? rules.minimumTaskAmount
              : _summary.registrationRewardThreshold);
    final isCompleted = progress.qualified || progress.progressRatio >= 1.0;
    final progressPercent = isCompleted ? 100 : progress.progressPercent;
    final progressRatio = isCompleted ? 1.0 : progress.progressRatio;

    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.lg),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimens.smMd),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  color: Color(0xFF8E24AA),
                  size: 24,
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Registration Reward',
                      style: TextStyle(
                        fontSize: AppDimens.fontXl,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$ ${regReward.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: AppDimens.fontXl3,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8E24AA),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.smMd,
                  vertical: AppDimens.xs,
                ),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                ),
                child: Text(
                  isCompleted ? 'Completed' : '$progressPercent% complete',
                  style: TextStyle(
                    color: isCompleted ? AppColors.success : AppColors.warning,
                    fontSize: AppDimens.fontXs,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.md),
          Text(
            isCompleted
                ? 'Congratulations! You completed verified tasks worth \$ ${threshold.toStringAsFixed(0)} and earned \$ ${regReward.toStringAsFixed(0)} cashback.'
                : 'Complete verified tasks worth \$ ${threshold.toStringAsFixed(0)} combined to earn \$ ${regReward.toStringAsFixed(0)} cashback.',
            style: const TextStyle(
              fontSize: AppDimens.fontSm,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.md),
          LinearProgressIndicator(
            value: progressRatio,
            backgroundColor: AppColors.cardBorder,
            valueColor: AlwaysStoppedAnimation<Color>(
              isCompleted ? AppColors.success : AppColors.primary,
            ),
            borderRadius: BorderRadius.circular(AppDimens.radiusFull),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildReferralRewardCard({
    Key? key,
    required bool isMobile,
    required WalletSummaryData wallet,
    required ProgramRules rules,
  }) {
    final referralReward = rules.referralReward > 0 ? rules.referralReward : 15;

    return Container(
      key: key,
      padding: const EdgeInsets.all(AppDimens.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimens.smMd),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                child: const Icon(
                  Icons.people_alt_rounded,
                  color: Color(0xFF8E24AA),
                  size: 24,
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Referral Reward',
                      style: TextStyle(
                        fontSize: AppDimens.fontXl,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$ ${referralReward.toStringAsFixed(0)} per successful referral',
                      style: const TextStyle(
                        fontSize: AppDimens.fontLg,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8E24AA),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.md),
          Text(
            'For every provider you refer who completes a qualifying task, you earn \$ ${referralReward.toStringAsFixed(0)}.',
            style: const TextStyle(
              fontSize: AppDimens.fontSm,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.lg),

          // Wallet Summary Stats (API fields: available, pending, reserved, redeemed, reversed)
          LayoutBuilder(
            builder: (context, boxConstraints) {
              final isSmall = boxConstraints.maxWidth < 600;
              final statCards = [
                _buildMiniStatCard(
                  title: 'Available Balance',
                  value: '\$ ${wallet.availableBalance.toStringAsFixed(2)}',
                  subtitle: 'Available to redeem',
                  color: AppColors.success,
                ),
                _buildMiniStatCard(
                  title: 'Pending Balance',
                  value: '\$ ${wallet.pendingBalance.toStringAsFixed(2)}',
                  subtitle: 'Awaiting clearance',
                  color: AppColors.warning,
                ),
                _buildMiniStatCard(
                  title: 'Reserved Balance',
                  value: '\$ ${wallet.reservedBalance.toStringAsFixed(2)}',
                  subtitle: 'In processing',
                  color: const Color(0xFFCA8A04),
                ),
                _buildMiniStatCard(
                  title: 'Redeemed Total',
                  value: '\$ ${wallet.redeemedTotal.toStringAsFixed(2)}',
                  subtitle: 'Used as credit',
                  color: const Color(0xFF8E24AA),
                ),
                _buildMiniStatCard(
                  title: 'Reversed Total',
                  value: '\$ ${wallet.reversedTotal.toStringAsFixed(2)}',
                  subtitle: 'Reversed or expired',
                  color: AppColors.textSecondary,
                ),
              ];

              final count = isSmall ? 2 : 3;
              final spacing = AppDimens.sm;
              final width =
                  (boxConstraints.maxWidth - (spacing * (count - 1))) / count;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: statCards
                    .map((c) => SizedBox(width: width, child: c))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStatCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: AppDimens.fontSm,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: AppDimens.fontXl,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: AppDimens.fontXs,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildTabBar(bool isCompact) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: AppColors.primaryDark,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: TextStyle(
          fontSize: isCompact ? AppDimens.fontSm : AppDimens.fontLg,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: isCompact ? AppDimens.fontSm : AppDimens.fontLg,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(
            icon: const Icon(Icons.card_giftcard_rounded, size: 20),
            text: isCompact ? 'Rewards' : 'Reward & Cashback Activity',
          ),
          Tab(
            icon: const Icon(Icons.receipt_long_rounded, size: 20),
            text: isCompact ? 'Transactions' : 'Transactions',
          ),
          Tab(
            icon: const Icon(Icons.people_alt_rounded, size: 20),
            text: isCompact ? 'Refer FnF' : 'Refer Friends & Family (FnF)',
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TAB 1: LEDGER
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildLedgerSection(bool isNarrow) {
    return WalletRewardsHistorySection(
      program: 'seeker',
      isMobile: isNarrow,
    );
  }





  // ─────────────────────────────────────────────────────────────────────────
  // TAB 2: REFERRAL & SHARE
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildReferralSection({
    required bool isNarrow,
    required bool isMobile,
    required String referralCode,
    required String referralLink,
    required ProgramRules rules,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppDimens.xl),
        if (isNarrow)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildShareLinkCard(
                isMobile: isMobile,
                referralCode: referralCode,
                referralLink: referralLink,
                rules: rules,
              ),
              const SizedBox(height: AppDimens.lg),
              _buildEmailInviteCard(),
              const SizedBox(height: AppDimens.lg),
              _buildReferredFriendsCard(),
            ],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildShareLinkCard(
                      isMobile: isMobile,
                      referralCode: referralCode,
                      referralLink: referralLink,
                      rules: rules,
                    ),
                    const SizedBox(height: AppDimens.xl),
                    _buildEmailInviteCard(),
                  ],
                ),
              ),
              const SizedBox(width: AppDimens.xl),
              Expanded(flex: 5, child: _buildReferredFriendsCard()),
            ],
          ),
        const SizedBox(height: AppDimens.xl),
      ],
    );
  }

  Widget _buildShareLinkCard({
    required bool isMobile,
    required String referralCode,
    required String referralLink,
    required ProgramRules rules,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.share_rounded, color: AppColors.primary, size: 20),
              const SizedBox(width: AppDimens.sm),
              const Text(
                'SHARE YOUR REFERRAL LINK',
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.lg),

          // Referral Link Display with Copy
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.md,
              vertical: AppDimens.sm,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    referralLink,
                    style: const TextStyle(
                      fontSize: AppDimens.fontSm,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppDimens.sm),
                TextButton.icon(
                  onPressed: () =>
                      _copyToClipboard(referralLink, 'Referral Link'),
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.sm,
                      vertical: AppDimens.xs,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.md),
          const Text(
            'Share via:',
            style: TextStyle(
              fontSize: AppDimens.fontSm,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          Row(
            children: [
              Expanded(
                child: _buildShareButton(
                  icon: const FaIcon(
                    FontAwesomeIcons.whatsapp,
                    color: Colors.white,
                  ),
                  label: 'WhatsApp',
                  color: const Color(0xFF25D366),
                  onTap: () => _shareViaWhatsApp(
                    referralCode: referralCode,
                    referralLink: referralLink,
                    reward: rules.referralReward,
                  ),
                  isMobile: isMobile,
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              Expanded(
                child: _buildShareButton(
                  icon: const FaIcon(
                    FontAwesomeIcons.facebookMessenger,
                    color: Colors.white,
                  ),
                  label: 'Messenger',
                  color: const Color(0xFF0084FF),
                  onTap: () => _shareViaMessenger(referralLink),
                  isMobile: isMobile,
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              Expanded(
                child: _buildShareButton(
                  icon: const Icon(Icons.sms_outlined, color: Colors.white),
                  label: 'Message',
                  color: AppColors.accent,
                  onTap: () => _shareViaSMS(
                    referralCode: referralCode,
                    referralLink: referralLink,
                    reward: rules.referralReward,
                  ),
                  isMobile: isMobile,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReferredFriendsCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimens.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Referred Friends & Family',
                style: TextStyle(
                  fontSize: AppDimens.fontLg,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _showAllReferredFriendsDialog,
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.md),
          Consumer(
            builder: (context, ref, child) {
              final asyncRecent = ref.watch(
                recentReferredUsersProvider('seeker'),
              );
              return asyncRecent.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppDimens.xl),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, stack) => Container(
                  padding: const EdgeInsets.all(AppDimens.xl),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.group_outlined,
                        size: 40,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(height: AppDimens.sm),
                      const Text(
                        'No referred friends yet',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppDimens.xs),
                      const Text(
                        'Share your referral link with friends & family to earn rewards!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: AppColors.textHint),
                      ),
                    ],
                  ),
                ),
                data: (items) {
                  final previewItems = items.take(5).toList();
                  if (previewItems.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(AppDimens.xl),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.group_outlined,
                            size: 40,
                            color: AppColors.textHint,
                          ),
                          const SizedBox(height: AppDimens.sm),
                          const Text(
                            'No referred friends yet',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppDimens.xs),
                          const Text(
                            'Share your referral link to earn rewards when they join and book services!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textHint,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: previewItems.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1, color: AppColors.cardBorder),
                    itemBuilder: (context, index) {
                      return ReferredUserTile(item: previewItems[index]);
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  // DUMMY DATA COMMENTED OUT - DO NOT REMOVE
  /*
  Widget _buildMockFriendsList() {
    final dateFormat = DateFormat('dd MMM yyyy');
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _referral.friends.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: AppColors.cardBorder),
      itemBuilder: (context, index) {
        final friend = _referral.friends[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: friend.isQualified
                    ? AppColors.primaryLight
                    : const Color(0xFFF3F4F6),
                child: Text(
                  friend.initials,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: friend.isQualified
                        ? AppColors.primaryDark
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.name,
                      style: const TextStyle(
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.sm,
                        vertical: AppDimens.xs,
                      ),
                      decoration: BoxDecoration(
                        color: friend.isQualified
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusFull,
                        ),
                      ),
                      child: Text(
                        friend.statusText,
                        style: TextStyle(
                          fontSize: AppDimens.fontXs,
                          fontWeight: FontWeight.w600,
                          color: friend.isQualified
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Joined ${dateFormat.format(friend.joinedDate)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                friend.isQualified
                    ? '+\$${friend.rewardEarned.toStringAsFixed(2)}'
                    : 'Pending',
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  fontWeight: FontWeight.bold,
                  color: friend.isQualified
                      ? AppColors.success
                      : AppColors.warning,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  */

  void _showAllReferredFriendsDialog() {
    showReferredUsersDialog(context, defaultProgram: 'seeker');
  }

  Widget _buildEmailInviteCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimens.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.email_outlined, color: AppColors.accent, size: 20),
              const SizedBox(width: AppDimens.sm),
              const Text(
                'INVITE VIA EMAIL',
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.xs),
          const Text(
            'Send a personalized invitation directly to your friend\'s email inbox',
            style: TextStyle(
              fontSize: AppDimens.fontSm,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.lg),
          TextField(
            controller: _emailController,
            enabled: !_isSendingEmail,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) {
              if (_inviteError != null) {
                setState(() => _inviteError = null);
              }
            },
            decoration: InputDecoration(
              hintText: 'friend@example.com',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimens.md,
                vertical: AppDimens.sm,
              ),
            ),
          ),
          const SizedBox(height: AppDimens.md),
          TextField(
            controller: _messageController,
            enabled: !_isSendingEmail,
            maxLines: 4,
            maxLength: 200,
            decoration: InputDecoration(
              hintText: 'Write a personal note (optional)...',
              alignLabelWithHint: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.all(AppDimens.md),
            ),
          ),
          const SizedBox(height: AppDimens.md),
          ReferralInviteHelper.buildAutoLinkInfoNote(),
          const SizedBox(height: AppDimens.lg),
          ReferralInviteHelper.buildErrorBanner(_inviteError),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSendingEmail ? null : _sendEmailInvitation,
              icon: _isSendingEmail
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 18),
              label: Text(_isSendingEmail ? 'Sending...' : 'Send Invitation'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.78),
                disabledForegroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: AppDimens.sm),
        ],
      ),
    );
  }

  Widget _buildShareButton({
    required Widget icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isMobile = false,
  }) {
    final iconWidget = IconTheme(
      data: const IconThemeData(size: 18, color: Colors.white),
      child: icon,
    );

    if (isMobile) {
      return Tooltip(
        message: label,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.sm,
              vertical: AppDimens.sm,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            ),
            elevation: 0,
          ),
          child: iconWidget,
        ),
      );
    }

    return ElevatedButton.icon(
      onPressed: onTap,
      icon: iconWidget,
      label: Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, maxLines: 1, softWrap: false),
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.sm,
          vertical: AppDimens.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        ),
        elevation: 0,
      ),
    );
  }
}
