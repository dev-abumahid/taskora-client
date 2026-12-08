import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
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
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:url_launcher/url_launcher.dart';

class SeekerWalletMobileScreen extends ConsumerStatefulWidget {
  const SeekerWalletMobileScreen({super.key});

  @override
  ConsumerState<SeekerWalletMobileScreen> createState() =>
      _SeekerWalletMobileScreenState();
}

class _SeekerWalletMobileScreenState
    extends ConsumerState<SeekerWalletMobileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  bool _isSendingEmail = false;
  String? _inviteError;
  final SeekerWalletSummary _summary = SeekerWalletMockData.summary;
  final ReferralInfo _referral = SeekerWalletMockData.referralInfo;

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
        content: Text('$label copied!'),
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
    final link = referralLink ?? formatReferralLinkWithHash(_referral.referralLink);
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
    await _launchAppOrStore(
      Uri.parse('whatsapp://send?text=$message'),
      androidStoreUrl:
          'https://play.google.com/store/apps/details?id=com.whatsapp',
      iosStoreUrl: 'https://apps.apple.com/app/whatsapp-messenger/id310633997',
    );
  }

  Future<void> _shareViaMessenger([String? referralLink]) async {
    final link = referralLink ?? formatReferralLinkWithHash(_referral.referralLink);
    final message = Uri.encodeComponent(link);
    await _launchAppOrStore(
      Uri.parse('fb-messenger://share?link=$message'),
      androidStoreUrl:
          'https://play.google.com/store/apps/details?id=com.facebook.orca',
      iosStoreUrl: 'https://apps.apple.com/app/messenger/id454638411',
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
    await _launchAppOrStore(
      Uri.parse('sms:?body=$message'),
      androidStoreUrl:
          'https://play.google.com/store/apps/details?id=com.google.android.apps.messaging',
      iosStoreUrl: 'https://apps.apple.com/app/messages/id1146560473',
    );
  }

  Future<void> _launchAppOrStore(
    Uri appUri, {
    required String androidStoreUrl,
    required String iosStoreUrl,
  }) async {
    if (await canLaunchUrl(appUri) &&
        await launchUrl(appUri, mode: LaunchMode.externalApplication)) {
      return;
    }

    if (!mounted) return;
    final platform = Theme.of(context).platform;
    final storeUri = Uri.parse(
      platform == TargetPlatform.iOS ? iosStoreUrl : androidStoreUrl,
    );
    if (await canLaunchUrl(storeUri)) {
      await launchUrl(storeUri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      _copyToClipboard(_getReferralMessage(), 'Message');
    }
  }

  void _showRulesBottomSheet(ProgramRules rules) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimens.radiusXl),
        ),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.85,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(AppDimens.lg),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.cardBorder,
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusFull,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.md),
                  const Text(
                    'Rewards & Cashback Rules',
                    style: TextStyle(
                      fontSize: AppDimens.fontXl,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.sm),
                  Text(
                    'Earn \$${rules.registrationReward.toStringAsFixed(0)} on your first qualifying task and \$${rules.referralReward.toStringAsFixed(0)} per referral.',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppDimens.fontSmMd,
                    ),
                  ),
                  const SizedBox(height: AppDimens.lg),
                  _buildRuleTile(
                    icon: Icons.card_giftcard_rounded,
                    title: 'Earn on Referrals & First Task',
                    description:
                        'Earn \$${rules.registrationReward.toStringAsFixed(0)} welcome cashback on your first qualifying task (\$${rules.minimumTaskAmount.toStringAsFixed(0)}+), and \$${rules.referralReward.toStringAsFixed(0)} for every friend who signs up and completes a qualifying task.',
                  ),
                  _buildRuleTile(
                    icon: Icons.lock_clock_rounded,
                    title: '${rules.holdingPeriodDays}-Day Lock Period',
                    description:
                        'Referral rewards become usable ${rules.holdingPeriodDays} days post-task, provided the booking is not cancelled, refunded, or disputed.',
                  ),
                  _buildRuleTile(
                    icon: Icons.calculate_outlined,
                    title: 'Fee & Checkout Deduction',
                    description:
                        'Cashback is subtracted from your task value before the GST-inclusive Taskora fee is calculated. Multiple rewards can be combined.',
                  ),
                  _buildRuleTile(
                    icon: Icons.schedule_rounded,
                    title: 'Expiry & Reminders',
                    description:
                        'Promotional cashback earliest expiry is redeemed first at checkout. Notifications are sent prior to expiry.',
                  ),
                  _buildRuleTile(
                    icon: Icons.shield_outlined,
                    title: 'Platform Anti-Abuse Rules',
                    description:
                        'Attribution is locked upon registration. Self-referrals or accounts sharing payment methods, devices, or identity are strictly excluded.',
                  ),
                  const SizedBox(height: AppDimens.lg),
                  PrimaryButton(
                    label: 'Got it',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRuleTile({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimens.sm),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: AppDimens.fontSm,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingView() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Rewards & Wallet',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        leading: InkWell(
          child: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/seeker');
            }
          },
        ),
        elevation: 0,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
      ),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3.5,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            SizedBox(height: AppDimens.md),
            Text(
              'Loading rewards & wallet data...',
              style: TextStyle(
                fontSize: AppDimens.fontSm,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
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
      return _buildLoadingView();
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
      appBar: AppBar(
        title: const Text(
          'Rewards & Wallet',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        leading: InkWell(
          child: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/seeker');
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            tooltip: 'Rules & Info',
            onPressed: () => _showRulesBottomSheet(rules),
          ),
        ],
        elevation: 0,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(referralSummaryProvider);
            ref.invalidate(referralProgressProvider);
            ref.invalidate(walletSummaryProvider);
            ref.invalidate(recentReferredUsersProvider('seeker'));
            await ref.read(referralSummaryProvider.future);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppDimens.screenHPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRegistrationRewardProgressCard(
                  key: const ValueKey('seeker_mobile_reg_reward_card'),
                  progress: progress,
                  rules: rules,
                ),
                const SizedBox(height: AppDimens.md),
                // Main Wallet Balance Card
                _buildReferralRewardCard(
                  key: const ValueKey('seeker_mobile_referral_reward_card'),
                  wallet: wallet,
                  rules: rules,
                ),
                const SizedBox(height: AppDimens.md),

                // Referral sharing and email invitation
                _buildReferralCard(
                  referralCode: referralCode,
                  referralLink: referralLink,
                  rules: rules,
                ),
                const SizedBox(height: AppDimens.md),
                _buildEmailInviteCard(),
                const SizedBox(height: AppDimens.lg),

                // Tab Bar Container
                _buildTabBar(),
                const SizedBox(height: AppDimens.md),

                // Tab View Content
                AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, _) {
                    return _tabController.index == 0
                        ? _buildLedgerTab()
                        : _tabController.index == 1
                            ? const WalletTransactionsHistorySection(
                                walletType: 'seeker_cashback',
                                isMobile: true,
                              )
                            : _buildFriendsTab();
                  },
                ),
              ],
            ),
          ),
        ),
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.card_giftcard_rounded, color: AppColors.primary),
              const SizedBox(width: AppDimens.sm),
              const Expanded(
                child: Text(
                  'Registration Reward',
                  style: TextStyle(
                    fontSize: AppDimens.fontLg,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                '\$ ${regReward.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: AppDimens.fontXl,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.sm),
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
            minHeight: 7,
          ),
          const SizedBox(height: AppDimens.xs),
          Row(
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                ),
                child: Text(
                  isCompleted ? 'Completed (100%)' : '$progressPercent%',
                  style: TextStyle(
                    fontSize: AppDimens.fontXs,
                    fontWeight: FontWeight.w700,
                    color: isCompleted
                        ? AppColors.success
                        : AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReferralRewardCard({
    Key? key,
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
                padding: const EdgeInsets.all(AppDimens.sm),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                child: const Icon(
                  Icons.people_alt_rounded,
                  color: Color(0xFF8E24AA),
                  size: 20,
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
                        fontSize: AppDimens.fontLg,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '\$ ${referralReward.toStringAsFixed(0)} per referral',
                      style: const TextStyle(
                        fontSize: AppDimens.fontSm,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8E24AA),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            'Earn \$ ${referralReward.toStringAsFixed(0)} for every friend you refer who completes a qualifying task.',
            style: const TextStyle(
              fontSize: AppDimens.fontSm,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.md),
          // Wallet Summary Stats (Wrap responsive grid)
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
      padding: const EdgeInsets.all(AppDimens.smMd),
      decoration: BoxDecoration(
        color: AppColors.background,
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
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

  Widget _buildEmailInviteCard() {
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
          const Text(
            'INVITE VIA EMAIL',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          TextField(
            controller: _emailController,
            enabled: !_isSendingEmail,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) {
              if (_inviteError != null) {
                setState(() => _inviteError = null);
              }
            },
            decoration: const InputDecoration(
              hintText: "Enter friend's email",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          SizedBox(
            height: 110,
            child: TextField(
              controller: _messageController,
              enabled: !_isSendingEmail,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Write a personal note (Optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          ReferralInviteHelper.buildAutoLinkInfoNote(),
          const SizedBox(height: AppDimens.mdLg),
          ReferralInviteHelper.buildErrorBanner(_inviteError),
          PrimaryButton(
            label: 'Send invitation',
            isLoading: _isSendingEmail,
            onPressed: _isSendingEmail ? null : _sendEmailInvitation,
          ),
        ],
      ),
    );
  }

  Widget _buildReferralCard({
    required String referralCode,
    required String referralLink,
    required ProgramRules rules,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.mdLg),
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
                padding: const EdgeInsets.all(AppDimens.xs),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                ),
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  color: AppColors.accentDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppDimens.smMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Refer Friends & Family (FnF)',
                      style: TextStyle(
                        fontSize: AppDimens.fontMdLg,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Give \$ ${rules.registrationReward.toStringAsFixed(0)} welcome credit, get \$ ${rules.referralReward.toStringAsFixed(0)} cashback',
                      style: const TextStyle(
                        fontSize: AppDimens.fontXs,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.md),

          // "SHARE YOUR REFERRAL LINK" Section
          Container(
            padding: const EdgeInsets.all(AppDimens.md),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.1),
                  AppColors.primary.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.share_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: AppDimens.xs),
                    const Text(
                      'SHARE YOUR REFERRAL LINK',
                      style: TextStyle(
                        fontSize: AppDimens.fontSm,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.sm),

                // Referral Link Display
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.sm,
                    vertical: AppDimens.xs,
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
                            fontSize: AppDimens.fontXs,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppDimens.xs),
                      TextButton(
                        onPressed: () => _copyToClipboard(
                          referralLink,
                          'Referral Link',
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.xs,
                            vertical: 2,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Copy',
                          style: TextStyle(fontSize: AppDimens.fontXs),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.sm),

                // Share via text
                const Text(
                  'Share via:',
                  style: TextStyle(
                    fontSize: AppDimens.fontXs,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppDimens.xs),

                // Share Buttons
                Row(
                  children: [
                    Expanded(
                      child: _buildMobileShareButton(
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
                      ),
                    ),
                    const SizedBox(width: AppDimens.xs),
                    Expanded(
                      child: _buildMobileShareButton(
                        icon: const FaIcon(
                          FontAwesomeIcons.facebookMessenger,
                          color: Colors.white,
                        ),
                        label: 'Messenger',
                        color: const Color(0xFF0084FF),
                        onTap: () => _shareViaMessenger(referralLink),
                      ),
                    ),
                    const SizedBox(width: AppDimens.xs),
                    Expanded(
                      child: _buildMobileShareButton(
                        icon: const Icon(
                          Icons.sms_outlined,
                          color: Colors.white,
                        ),
                        label: 'Message',
                        color: AppColors.accent,
                        onTap: () => _shareViaSMS(
                          referralCode: referralCode,
                          referralLink: referralLink,
                          reward: rules.referralReward,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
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
        labelStyle: const TextStyle(
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w600,
        ),
        tabs: [
          const Tab(text: 'Cashback History'),
          const Tab(text: 'Transactions'),
          Tab(text: 'Invited Friends (${_referral.friends.length})'),
        ],
      ),
    );
  }

  Widget _buildLedgerTab() {
    return const WalletRewardsHistorySection(
      program: 'seeker',
      isMobile: true,
    );
  }

  Widget _buildFriendsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Consumer(
          builder: (context, ref, child) {
            final asyncRecent = ref.watch(recentReferredUsersProvider('seeker'));
            return asyncRecent.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppDimens.xl),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, stack) => Container(
                color: AppColors.surface,
                padding: const EdgeInsets.all(AppDimens.xl),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.group_outlined, size: 36, color: AppColors.textHint),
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
                    color: AppColors.surface,
                    padding: const EdgeInsets.all(AppDimens.xl),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.group_outlined, size: 36, color: AppColors.textHint),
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
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: previewItems.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, color: AppColors.cardBorder),
                  itemBuilder: (context, index) {
                    return Container(
                      color: AppColors.surface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.md,
                      ),
                      child: ReferredUserTile(item: previewItems[index]),
                    );
                  },
                );
              },
            );
          },
        ),
        _buildFriendsViewAllButton(),
      ],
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
        return Container(
          color: AppColors.surface,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.md,
            vertical: AppDimens.smMd,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: friend.isQualified
                    ? AppColors.primaryLight
                    : const Color(0xFFF3F4F6),
                child: Text(
                  friend.initials,
                  style: TextStyle(
                    fontSize: AppDimens.fontSm,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      friend.statusText,
                      style: TextStyle(
                        fontSize: AppDimens.fontXs,
                        color: friend.isQualified
                            ? AppColors.success
                            : AppColors.textSecondary,
                      ),
                    ),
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
              const SizedBox(width: AppDimens.sm),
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

  Widget _buildFriendsViewAllButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: _showAllFriendsBottomSheet,
        child: const Text('View all'),
      ),
    );
  }

  void _showAllFriendsBottomSheet() {
    showReferredUsersBottomSheet(context, defaultProgram: 'seeker');
  }

  Widget _buildMobileShareButton({
    required Widget icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.xs,
          vertical: AppDimens.xs,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        ),
        elevation: 0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTheme(
            data: const IconThemeData(size: 20, color: Colors.white),
            child: icon,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
