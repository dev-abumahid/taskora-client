import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_fraud_flag_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_reward_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/dialog/fraud_flag_review_dialog.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

void showFraudFlagDetailDialog({
  required BuildContext context,
  required AdminReferralFraudFlagItemModel item,
}) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => FraudFlagDetailDialog(item: item),
  );
}

class FraudFlagDetailDialog extends ConsumerWidget {
  final AdminReferralFraudFlagItemModel item;

  const FraudFlagDetailDialog({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFmt = DateFormat('dd MMM yyyy, hh:mm a');
    final isResolved = item.status == 'cleared' || item.status == 'confirmed';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 18, 16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _getRiskBgColor(item.riskLevel),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: _getRiskBorderColor(item.riskLevel)),
                      ),
                      child: Icon(
                        Icons.shield_outlined,
                        color: _getRiskTextColor(item.riskLevel),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${item.rule.replaceAll('_', ' ').toUpperCase()} FLAG',
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _getStatusBgColor(item.status),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: _getStatusBorderColor(item.status)),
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
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Flag ID: ${item.id}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded,
                          size: 20, color: Color(0xFF9CA3AF)),
                      hoverColor: const Color(0xFFF3F4F6),
                      splashRadius: 18,
                      tooltip: 'Close',
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE5E7EB)),

              // 2. Scrollable Body Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quick Summary Metrics Bar
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildMetricTile(
                                label: 'Risk Level',
                                value: item.riskLevel.toUpperCase(),
                                valueColor: _getRiskTextColor(item.riskLevel),
                              ),
                            ),
                            Container(
                                width: 1,
                                height: 32,
                                color: const Color(0xFFE5E7EB)),
                            Expanded(
                              child: _buildMetricTile(
                                label: 'Rule Type',
                                value: item.rule.replaceAll('_', ' '),
                              ),
                            ),
                            Container(
                                width: 1,
                                height: 32,
                                color: const Color(0xFFE5E7EB)),
                            Expanded(
                              child: _buildMetricTile(
                                label: 'Detected At',
                                value: _formatDate(item.createdAt, dateFmt),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Side-by-Side User Comparison
                      const Text(
                        'Matched Account Profiles',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Flagged User
                          Expanded(
                            child: _buildUserProfileCard(
                              title: 'Flagged User',
                              badgeColor: const Color(0xFFEFF6FF),
                              badgeTextColor: const Color(0xFF1D4ED8),
                              user: item.user,
                              userId: item.userId,
                              context: context,
                            ),
                          ),
                          const SizedBox(width: 14),
                          // Related User
                          Expanded(
                            child: _buildUserProfileCard(
                              title: 'Matched Account',
                              badgeColor: const Color(0xFFFFF7ED),
                              badgeTextColor: const Color(0xFFC2410C),
                              user: item.relatedUser,
                              userId: item.relatedUserId,
                              context: context,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Detection Details & Evidence
                      const Text(
                        'Detection Evidence & References',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Matched Fields
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(
                                  width: 140,
                                  child: Text(
                                    'Matched Fields:',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF4B5563),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: (item.details?.allMatchedFields ??
                                            [item.rule])
                                        .map(
                                          (f) => Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEF2F2),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                  color:
                                                      const Color(0xFFFECACA)),
                                            ),
                                            child: Text(
                                              f.replaceAll('_', ' '),
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFFDC2626),
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              ],
                            ),

                            if (item.referralId != null) ...[
                              const SizedBox(height: 12),
                              _buildReferenceRow(
                                label: 'Referral Record ID:',
                                value: item.referralId!,
                                context: context,
                              ),
                            ],

                            if (item.rewardId != null) ...[
                              const SizedBox(height: 10),
                              _buildReferenceRow(
                                label: 'Associated Reward ID:',
                                value: item.rewardId!,
                                context: context,
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Audit & Review Status Box
                      const Text(
                        'Investigation & Audit Trail',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isResolved
                              ? (item.status == 'cleared'
                                  ? const Color(0xFFECFDF5).withValues(alpha: 0.5)
                                  : const Color(0xFFFEF2F2).withValues(alpha: 0.5))
                              : const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isResolved
                                ? (item.status == 'cleared'
                                    ? const Color(0xFFA7F3D0)
                                    : const Color(0xFFFECACA))
                                : const Color(0xFFE5E7EB),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isResolved
                                          ? (item.status == 'cleared'
                                              ? Icons.check_circle_outline_rounded
                                              : Icons.cancel_outlined)
                                          : Icons.schedule_rounded,
                                      size: 16,
                                      color: isResolved
                                          ? (item.status == 'cleared'
                                              ? const Color(0xFF059669)
                                              : const Color(0xFFDC2626))
                                          : const Color(0xFFF59E0B),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      isResolved
                                          ? 'Status: ${item.status.toUpperCase()}'
                                          : 'Status: PENDING REVIEW',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: isResolved
                                            ? (item.status == 'cleared'
                                                ? const Color(0xFF065F46)
                                                : const Color(0xFF991B1B))
                                            : const Color(0xFF92400E),
                                      ),
                                    ),
                                  ],
                                ),
                                if (item.reviewedAt != null)
                                  Text(
                                    _formatDate(item.reviewedAt!, dateFmt),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                              ],
                            ),
                            if (item.reviewedBy != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Reviewed by Admin ID: ${item.reviewedBy}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF4B5563),
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              'Resolution Note: ${item.details?.resolutionNote?.isNotEmpty == true ? item.details!.resolutionNote : (isResolved ? "No resolution note provided" : "Awaiting investigation by an administrator.")}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontStyle: item.details?.resolutionNote == null
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                                color: const Color(0xFF374151),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE5E7EB)),

              // 3. Footer
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: const BoxDecoration(
                  color: Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Flagged Record: ${item.id.substring(0, 8)}...',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                        fontFamily: 'monospace',
                      ),
                    ),
                    Row(
                      children: [
                        PrimaryButton(
                          label: 'Close',
                          isOutlined: true,
                          width: null,
                          height: 38,
                          textColor: const Color(0xFF374151),
                          borderSide:
                              const BorderSide(color: Color(0xFFD1D5DB)),
                          borderRadius: BorderRadius.circular(8),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 12),
                        PrimaryButton(
                          label: isResolved ? 'Update Review' : 'Review & Resolve',
                          width: null,
                          height: 38,
                          color: AppColors.primaryNew,
                          textColor: Colors.white,
                          prefixIcon: Icons.edit_note_rounded,
                          borderRadius: BorderRadius.circular(8),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          onPressed: () async {
                            Navigator.of(context).pop();
                            await showFraudFlagReviewDialog(
                              context: context,
                              item: item,
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: valueColor ?? const Color(0xFF111827),
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildUserProfileCard({
    required String title,
    required Color badgeColor,
    required Color badgeTextColor,
    required AdminRewardUserModel? user,
    required String? userId,
    required BuildContext context,
  }) {
    return Container(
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
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                ),
              ),
              if (user != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    user.role.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: badgeTextColor,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            user?.email ?? 'Unknown User',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          if (user?.referralCode != null)
            Row(
              children: [
                const Text(
                  'Ref Code: ',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
                ),
                Text(
                  user!.referralCode!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryNew,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 4),
          if (userId != null)
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: userId));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('User ID copied to clipboard'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              child: Row(
                children: [
                  const Text(
                    'User ID: ',
                    style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                  ),
                  Expanded(
                    child: Text(
                      userId,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                        fontFamily: 'monospace',
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.copy_rounded,
                      size: 13, color: Color(0xFF9CA3AF)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReferenceRow({
    required String label,
    required String value,
    required BuildContext context,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4B5563),
            ),
          ),
        ),
        Expanded(
          child: InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$label copied to clipboard'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            child: Row(
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.primaryNew,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.copy_rounded,
                    size: 14, color: AppColors.primaryNew),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(String iso, DateFormat fmt) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return fmt.format(dt);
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
