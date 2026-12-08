import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_reward_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/viewmodel/admin_referral_rewards_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:url_launcher/url_launcher.dart';

void showRewardDetailDialog({
  required BuildContext context,
  required String rewardId,
}) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => RewardDetailDialog(rewardId: rewardId),
  );
}

class RewardDetailDialog extends ConsumerStatefulWidget {
  final String rewardId;

  const RewardDetailDialog({super.key, required this.rewardId});

  @override
  ConsumerState<RewardDetailDialog> createState() => _RewardDetailDialogState();
}

class _RewardDetailDialogState extends ConsumerState<RewardDetailDialog> {
  final NumberFormat _currencyFmt =
      NumberFormat.currency(symbol: '\$', decimalDigits: 2);
  final DateFormat _dateTimeFmt = DateFormat('dd MMM yyyy, hh:mm a');

  bool _isLoading = true;
  String? _errorMessage;
  AdminRewardDetailModel? _detail;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await ref
          .read(adminReferralRewardsViewModelProvider.notifier)
          .fetchRewardDetail(widget.rewardId);
      if (mounted) {
        setState(() {
          _detail = res;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  String _formatRewardType(String type) {
    switch (type) {
      case 'provider_registration_reward':
        return 'Provider Registration Reward';
      case 'provider_referral_reward':
        return 'Provider Referral Reward';
      case 'seeker_first_task_cashback':
        return 'Seeker First Task Cashback';
      case 'seeker_referral_cashback':
        return 'Seeker Referral Cashback';
      default:
        return type.replaceAll('_', ' ').toUpperCase();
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
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogWidth = screenWidth > 800 ? 760.0 : screenWidth * 0.94;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: dialogWidth,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Modal Header
            _buildDialogHeader(context),
            const Divider(height: 1, color: Color(0xFFF3F4F6)),

            // Content
            Flexible(
              child: _isLoading
                  ? const SizedBox(
                      height: 320,
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppColors.primaryNew),
                        ),
                      ),
                    )
                  : _errorMessage != null
                      ? _buildErrorContent()
                      : _buildDetailContent(),
            ),

            // Modal Footer
            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Reward ID: ${widget.rewardId}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF9CA3AF),
                      fontFamily: 'monospace',
                    ),
                  ),
                  PrimaryButton(
                    label: 'Close',
                    isOutlined: true,
                    textColor: const Color(0xFF374151),
                    borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                    onPressed: () => Navigator.of(context).pop(),
                    height: 36,
                    width: 90,
                    fontSize: 12.5,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogHeader(BuildContext context) {
    final reward = _detail?.reward;
    final status = reward?.status ?? 'loading';
    final statusColor = _getStatusColor(status);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primaryNew.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.card_giftcard_rounded,
                color: AppColors.primaryNew, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reward != null
                      ? _formatRewardType(reward.rewardType)
                      : 'Reward Details',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Created: ${reward != null && reward.createdAt.isNotEmpty ? _formatIso(reward.createdAt) : '...'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          if (reward != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: reward.program == 'provider'
                    ? const Color(0xFFEFF6FF)
                    : const Color(0xFFFAF5FF),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: reward.program == 'provider'
                      ? const Color(0xFFBFDBFE)
                      : const Color(0xFFE9D5FF),
                ),
              ),
              child: Text(
                reward.program.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: reward.program == 'provider'
                      ? const Color(0xFF1D4ED8)
                      : const Color(0xFF7E22CE),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                status.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          IconButton(
            icon: const Icon(Icons.close, size: 20, color: Color(0xFF6B7280)),
            onPressed: () => Navigator.of(context).pop(),
            splashRadius: 18,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorContent() {
    return Container(
      padding: const EdgeInsets.all(28),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 44, color: AppColors.error),
          const SizedBox(height: 12),
          const Text(
            'Failed to load reward details',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _errorMessage ?? 'Unknown error',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Retry',
            isOutlined: true,
            prefixIcon: Icons.refresh_rounded,
            onPressed: _fetchDetail,
            height: 36,
            width: 110,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailContent() {
    final detail = _detail!;
    final reward = detail.reward;
    final user = reward.user;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Primary Highlight Hero Card
          _buildHeroCard(reward),
          const SizedBox(height: 16),

          // 2. Recipient / User Card
          if (user != null) ...[
            _buildUserSection(user, reward),
            const SizedBox(height: 16),
          ],

          // 3. Trigger Job & Qualifying Transaction
          if (detail.qualifyingJobs.isNotEmpty) ...[
            _buildQualifyingJobsSection(detail.qualifyingJobs),
            const SizedBox(height: 16),
          ],

          // 4. Anti-Fraud & Risk Checks
          _buildFraudFlagsSection(detail.fraudFlags),
        ],
      ),
    );
  }

  Widget _buildHeroCard(AdminReferralRewardItemModel reward) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reward Amount',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_currencyFmt.format(reward.amount)} ${reward.currency}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryNew,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Hold Period: ${reward.holdingPeriodDays} days',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Available: ${reward.availableAt != null ? _formatIsoDateOnly(reward.availableAt!) : 'Immediate'}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 12),

          // Key Metrics Grid
          Wrap(
            spacing: 24,
            runSpacing: 10,
            children: [
              _buildSmallHeroItem('Threshold Target',
                  _currencyFmt.format(reward.thresholdAmount)),
              _buildSmallHeroItem('Qualifying Volume',
                  _currencyFmt.format(reward.qualifyingTotalAtCreation)),
              if (reward.preHoldStatus != null)
                _buildSmallHeroItem('Pre-Hold Status', reward.preHoldStatus!),
              if (reward.activatedAt != null)
                _buildSmallHeroItem(
                    'Activated Date', _formatIso(reward.activatedAt!)),
              if (reward.reviewedAt != null)
                _buildSmallHeroItem(
                    'Reviewed Date', _formatIso(reward.reviewedAt!)),
            ],
          ),

          // Status Reason Alert
          if (reward.statusReason != null &&
              reward.statusReason!.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: reward.status == 'reversed' || reward.status == 'rejected'
                    ? const Color(0xFFFEF2F2)
                    : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: reward.status == 'reversed' ||
                          reward.status == 'rejected'
                      ? const Color(0xFFFECACA)
                      : const Color(0xFFBFDBFE),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    reward.status == 'reversed' || reward.status == 'rejected'
                        ? Icons.warning_amber_rounded
                        : Icons.info_outline_rounded,
                    size: 16,
                    color: reward.status == 'reversed' ||
                            reward.status == 'rejected'
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Note / Reason: ${reward.statusReason}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: reward.status == 'reversed' ||
                                reward.status == 'rejected'
                            ? const Color(0xFF991B1B)
                            : const Color(0xFF1E40AF),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSmallHeroItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
      ],
    );
  }

  Widget _buildUserSection(
      AdminRewardUserModel user, AdminReferralRewardItemModel reward) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.person_outline,
                    size: 16, color: Color(0xFF374151)),
              ),
              const SizedBox(width: 8),
              const Text(
                'Reward Recipient Profile',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                decoration: BoxDecoration(
                  color: user.isSuspended
                      ? const Color(0xFFFEE2E2)
                      : const Color(0xFFD1FAE5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  user.isSuspended ? 'SUSPENDED' : 'ACTIVE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: user.isSuspended
                        ? const Color(0xFF991B1B)
                        : const Color(0xFF065F46),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Email Address',
                        style:
                            TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                    const SizedBox(height: 2),
                    SelectableText(
                      user.email,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Role',
                        style:
                            TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                    const SizedBox(height: 2),
                    Text(
                      user.role.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Referral Code',
                        style:
                            TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                    const SizedBox(height: 2),
                    SelectableText(
                      user.referralCode ?? 'N/A',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                        color: AppColors.primaryNew,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQualifyingJobsSection(
      List<AdminRewardQualifyingJobModel> qualifyingJobs) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.work_outline_rounded,
                    size: 16, color: Color(0xFF374151)),
              ),
              const SizedBox(width: 8),
              const Text(
                'Qualifying Task & Transaction',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...qualifyingJobs.map((qJob) {
            final job = qJob.job;
            final payment = qJob.payment;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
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
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0E7FF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              job?.jobRef ?? 'TASK',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF3730A3),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            job?.title ?? 'Completed Task',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Counted: ${_currencyFmt.format(qJob.countedAmount)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ],
                  ),
                  if (payment != null) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: Color(0xFFE5E7EB)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Payment: ${_currencyFmt.format(payment.amount)} (${payment.method ?? 'stripe'})',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                        Text(
                          'Platform Fee: ${_currencyFmt.format(payment.platformFee)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                        if (payment.hostedInvoiceUrl != null)
                          InkWell(
                            onTap: () async {
                              final uri = Uri.parse(payment.hostedInvoiceUrl!);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri,
                                    mode: LaunchMode.externalApplication);
                              }
                            },
                            child: const Row(
                              children: [
                                Text(
                                  'Invoice',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryNew,
                                  ),
                                ),
                                SizedBox(width: 2),
                                Icon(Icons.open_in_new,
                                    size: 13, color: AppColors.primaryNew),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFraudFlagsSection(List<AdminRewardFraudFlagModel> flags) {
    final hasFlags = flags.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasFlags ? const Color(0xFFFDE68A) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: hasFlags
                      ? const Color(0xFFFEF3C7)
                      : const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  hasFlags ? Icons.shield_outlined : Icons.verified_outlined,
                  size: 16,
                  color: hasFlags
                      ? const Color(0xFFD97706)
                      : const Color(0xFF059669),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                hasFlags
                    ? 'Anti-Fraud & Security Checks (${flags.length})'
                    : 'Anti-Fraud Verification',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!hasFlags)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 16, color: Color(0xFF16A34A)),
                  SizedBox(width: 8),
                  Text(
                    'No security risks or fraud flags detected for this reward.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF15803D)),
                  ),
                ],
              ),
            )
          else
            ...flags.map((flag) {
              final isCleared = flag.status.toLowerCase() == 'cleared';
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        size: 16, color: Color(0xFFD97706)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Rule: ${flag.rule.replaceAll('_', ' ').toUpperCase()}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isCleared
                                      ? const Color(0xFFD1FAE5)
                                      : const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  flag.status.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isCleared
                                        ? const Color(0xFF065F46)
                                        : const Color(0xFF991B1B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (flag.details.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Matched Details: ${flag.details.entries.map((e) => '${e.key}: ${e.value}').join(', ')}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  String _formatIso(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return _dateTimeFmt.format(dt);
    } catch (_) {
      return iso;
    }
  }

  String _formatIsoDateOnly(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (_) {
      return iso;
    }
  }
}
