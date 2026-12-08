import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import '../../model/admin_reward_config.dart';
import '../../model/admin_reward_provider.dart';

class AdminRewardsPage extends ConsumerStatefulWidget {
  const AdminRewardsPage({super.key});

  @override
  ConsumerState<AdminRewardsPage> createState() => _AdminRewardsPageState();
}

class _AdminRewardsPageState extends ConsumerState<AdminRewardsPage> {
  late final TextEditingController _seekerRefCtrl;
  late final TextEditingController _seekerBonusCtrl;
  late final TextEditingController _providerRegCtrl;
  late final TextEditingController _providerRefCtrl;
  late final TextEditingController _feeCtrl;
  late final TextEditingController _expiryCtrl;
  late final TextEditingController _minTaskCtrl;

  @override
  void initState() {
    super.initState();
    final cfg = ref.read(adminRewardConfigProvider);
    _seekerRefCtrl = TextEditingController(
      text: cfg.seekerReferralAmount.toStringAsFixed(0),
    );
    _seekerBonusCtrl = TextEditingController(
      text: cfg.seekerFirstTaskBonus.toStringAsFixed(0),
    );
    _providerRegCtrl = TextEditingController(
      text: cfg.providerRegistrationBonus.toStringAsFixed(0),
    );
    _providerRefCtrl = TextEditingController(
      text: cfg.providerReferralBonus.toStringAsFixed(0),
    );
    _feeCtrl = TextEditingController(text: cfg.taskoraFeePercentage.toString());
    _expiryCtrl = TextEditingController(
      text: cfg.cashbackExpiryDays.toString(),
    );
    _minTaskCtrl = TextEditingController(
      text: cfg.minQualifyingTaskAmount.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _seekerRefCtrl.dispose();
    _seekerBonusCtrl.dispose();
    _providerRegCtrl.dispose();
    _providerRefCtrl.dispose();
    _feeCtrl.dispose();
    _expiryCtrl.dispose();
    _minTaskCtrl.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final updated = AdminRewardConfig(
      seekerReferralAmount: double.tryParse(_seekerRefCtrl.text) ?? 10.0,
      seekerFirstTaskBonus: double.tryParse(_seekerBonusCtrl.text) ?? 15.0,
      providerRegistrationBonus: double.tryParse(_providerRegCtrl.text) ?? 25.0,
      providerReferralBonus: double.tryParse(_providerRefCtrl.text) ?? 15.0,
      taskoraFeePercentage: double.tryParse(_feeCtrl.text) ?? 1.99,
      cashbackExpiryDays: int.tryParse(_expiryCtrl.text) ?? 90,
      lockPeriodStartDays: 7,
      lockPeriodEndDays: 14,
      minQualifyingTaskAmount: double.tryParse(_minTaskCtrl.text) ?? 100.0,
    );

    ref.read(adminRewardConfigProvider.notifier).updateConfig(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Reward and fee configurations saved! Seeker & Provider values updated in real time.',
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(adminRewardConfigProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.pageHPadding,
          vertical: AppDimens.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageBar(title: 'Rewards & Platform Settings'),
            const SizedBox(height: AppDimens.xs),
            const Text(
              'Configure referral cashback, registration bonuses, expiry timeline, and Taskora platform fees.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppDimens.fontMd,
              ),
            ),
            const SizedBox(height: AppDimens.lg),

            // Live Overview Banner
            // Container(
            //   padding: const EdgeInsets.all(AppDimens.lg),
            //   decoration: BoxDecoration(
            //     color: const Color(0xFFF0F5FF),
            //     borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            //     border: Border.all(color: const Color(0xFFD0E1FD)),
            //   ),
            //   child: Row(
            //     children: [
            //       const Icon(Icons.sync_rounded, color: AppColors.primary, size: 28),
            //       const SizedBox(width: AppDimens.md),
            //       Expanded(
            //         child: Column(
            //           crossAxisAlignment: CrossAxisAlignment.start,
            //           children: [
            //             const Text(
            //               'Live Synchronization Active',
            //               style: TextStyle(
            //                 fontSize: AppDimens.fontMd,
            //                 fontWeight: FontWeight.bold,
            //                 color: AppColors.primaryDark,
            //               ),
            //             ),
            //             Text(
            //               'Values configured here instantly govern what Seekers & Providers see on their dashboard (Seeker: \$${config.seekerReferralAmount.toStringAsFixed(0)} referral / \$${config.seekerFirstTaskBonus.toStringAsFixed(0)} welcome, Provider: \$${config.providerRegistrationBonus.toStringAsFixed(0)} reg / \$${config.providerReferralBonus.toStringAsFixed(0)} referral).',
            //               style: const TextStyle(
            //                 fontSize: AppDimens.fontSm,
            //                 color: AppColors.textSecondary,
            //               ),
            //             ),
            //           ],
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            // const SizedBox(height: AppDimens.xl),

            // Main Settings Forms
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Column 1: Seeker Settings
                Expanded(
                  child: _buildConfigCard(
                    title: 'Seeker Rewards & Cashback',
                    subtitle:
                        'Credits applied as promotional discount at checkout',
                    icon: Icons.person_outline_rounded,
                    color: AppColors.primary,
                    children: [
                      _buildInputField(
                        label: 'Referral Cashback per Friend',
                        controller: _seekerRefCtrl,
                        prefix: '\$',
                        hint: '10',
                        helper:
                            'Seeker receives this when referred friend completes a qualifying task',
                      ),
                      const SizedBox(height: AppDimens.md),
                      _buildInputField(
                        label: 'First Task Welcome Cashback',
                        controller: _seekerBonusCtrl,
                        prefix: '\$',
                        hint: '15',
                        helper:
                            'Awarded to new seekers on their first task (\$100+)',
                      ),
                      const SizedBox(height: AppDimens.md),
                      _buildInputField(
                        label: 'Cashback Expiry (Days)',
                        controller: _expiryCtrl,
                        suffix: 'Days',
                        hint: '90',
                        helper:
                            'Cashback expires if not redeemed within this timeframe',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimens.lg),

                // Column 2: Provider Settings
                Expanded(
                  child: _buildConfigCard(
                    title: 'Provider Bonuses & Incentives',
                    subtitle:
                        'Withdrawable cash bonuses for verified milestones',
                    icon: Icons.engineering_outlined,
                    color: const Color(0xFF8E24AA),
                    children: [
                      _buildInputField(
                        label: 'Registration Bonus',
                        controller: _providerRegCtrl,
                        prefix: '\$',
                        hint: '25',
                        helper:
                            'Unlocked after completing a qualifying job of \$100 or higher',
                      ),
                      const SizedBox(height: AppDimens.md),
                      _buildInputField(
                        label: 'Provider Referral Bonus',
                        controller: _providerRefCtrl,
                        prefix: '\$',
                        hint: '15',
                        helper:
                            'Awarded when referred provider completes a qualifying job',
                      ),
                      const SizedBox(height: AppDimens.md),
                      _buildStaticField(
                        label: 'Withdrawable Lock Period',
                        value: '7 – 14 Days',
                        helper:
                            'Mitigates refund, dispute, and cancellation fraud risks',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.lg),

            // Section 3: Platform Fee & Task Threshold
            _buildConfigCard(
              title: 'Platform Fee & Qualifying Threshold',
              subtitle: 'System-wide billing calculation rules',
              icon: Icons.payments_outlined,
              color: AppColors.accent,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildInputField(
                        label: 'Taskora Service Fee (%)',
                        controller: _feeCtrl,
                        suffix: '% (GST incl.)',
                        hint: '1.99',
                        helper:
                            'Calculated on task amount AFTER cashback deduction. GST is 1/11 of fee.',
                      ),
                    ),
                    const SizedBox(width: AppDimens.lg),
                    Expanded(
                      child: _buildInputField(
                        label: 'Minimum Qualifying Task Value',
                        controller: _minTaskCtrl,
                        prefix: '\$',
                        hint: '100',
                        helper:
                            'Minimum job price required to trigger welcome & referral rewards',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppDimens.xl),

            // Save Action Bar
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 220,
                child: PrimaryButton(
                  label: 'Save Configuration',
                  onPressed: _saveSettings,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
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
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: AppDimens.fontLg,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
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
              ),
            ],
          ),
          const SizedBox(height: AppDimens.lg),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    String? prefix,
    String? suffix,
    required String hint,
    required String helper,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: AppDimens.fontSmMd,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimens.xs),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            prefixText: prefix != null ? '$prefix ' : null,
            suffixText: suffix != null ? ' $suffix' : null,
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimens.md,
              vertical: AppDimens.smMd,
            ),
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
                width: 1.5,
              ),
            ),
          ),
        ),
        // const SizedBox(height: AppDimens.xxs),
        // Text(
        //   helper,
        //   style: const TextStyle(
        //     fontSize: AppDimens.fontXs,
        //     color: AppColors.textSecondary,
        //   ),
        // ),
      ],
    );
  }

  Widget _buildStaticField({
    required String label,
    required String value,
    required String helper,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: AppDimens.fontSmMd,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimens.xs),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.md,
            vertical: AppDimens.smMd,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        // const SizedBox(height: AppDimens.xxs),
        // Text(
        //   helper,
        //   style: const TextStyle(
        //     fontSize: AppDimens.fontXs,
        //     color: AppColors.textSecondary,
        //   ),
        // ),
      ],
    );
  }
}
