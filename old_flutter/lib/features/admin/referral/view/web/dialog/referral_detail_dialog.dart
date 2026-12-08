import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_connection_model.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

void showReferralDetailDialog({
  required BuildContext context,
  required AdminReferralItemModel item,
}) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => ReferralDetailDialog(item: item),
  );
}

class ReferralDetailDialog extends StatelessWidget {
  final AdminReferralItemModel item;

  const ReferralDetailDialog({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd MMM yyyy, hh:mm a');
    final isRejected = item.status == 'rejected';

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
                        color: _getStatusBgColor(item.status),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: _getStatusBorderColor(item.status)),
                      ),
                      child: Icon(
                        Icons.share_location_rounded,
                        color: _getStatusTextColor(item.status),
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
                              const Text(
                                'Referral Connection Detail',
                                style: TextStyle(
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
                                      color:
                                          _getStatusBorderColor(item.status)),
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
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Record ID: ${item.id}',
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

              // 2. Scrollable Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Overview Metric Strip
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildMetricTile(
                              label: 'Referral Code',
                              value: item.referralCode,
                              valueColor: AppColors.primaryNew,
                              isMonospace: true,
                            ),
                            Container(
                                width: 1,
                                height: 32,
                                color: const Color(0xFFE5E7EB)),
                            _buildMetricTile(
                              label: 'Source',
                              value: item.source.toUpperCase(),
                            ),
                            Container(
                                width: 1,
                                height: 32,
                                color: const Color(0xFFE5E7EB)),
                            _buildMetricTile(
                              label: 'Registered',
                              value: _formatDate(
                                  item.registeredAt ?? item.createdAt,
                                  dateFmt),
                            ),
                            Container(
                                width: 1,
                                height: 32,
                                color: const Color(0xFFE5E7EB)),
                            _buildMetricTile(
                              label: 'Qualified',
                              value: item.qualifiedAt != null
                                  ? _formatDate(item.qualifiedAt!, dateFmt)
                                  : 'Pending Task',
                              valueColor: item.qualifiedAt != null
                                  ? const Color(0xFF059669)
                                  : const Color(0xFF6B7280),
                            ),
                          ],
                        ),
                      ),

                      if (isRejected && item.rejectionReason != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  size: 18, color: Color(0xFFDC2626)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Referral Rejected / Disqualified',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF991B1B),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.rejectionReason!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFFB91C1C),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Side-by-Side User Profiles
                      const Text(
                        'Referral Parties Comparison',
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
                          // Referrer Card
                          Expanded(
                            child: _buildPartyCard(
                              title: 'Referrer (Inviter)',
                              user: item.referrer,
                              fallbackRole: item.referrerRole,
                              badgeBg: const Color(0xFFEFF6FF),
                              badgeFg: const Color(0xFF1D4ED8),
                              context: context,
                            ),
                          ),
                          const SizedBox(width: 14),
                          // Referred Card
                          Expanded(
                            child: _buildPartyCard(
                              title: 'Referred (New User)',
                              user: item.referred,
                              fallbackRole: item.referredRole,
                              badgeBg: const Color(0xFFECFDF5),
                              badgeFg: const Color(0xFF047857),
                              context: context,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Technical & Referral Tracking Details
                      const Text(
                        'Referral Details',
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
                          children: [
                            _buildInfoRow(
                              label: 'Referral Code Used:',
                              value: item.referralCode,
                              isCopyable: true,
                              context: context,
                            ),
                            const Divider(height: 16, color: Color(0xFFF3F4F6)),
                            _buildInfoRow(
                              label: 'Referral Channel:',
                              value: item.source.toUpperCase(),
                            ),
                            const Divider(height: 16, color: Color(0xFFF3F4F6)),
                            _buildInfoRow(
                              label: 'Referrer Role:',
                              value: (item.referrerRole ?? item.referrer?.role ?? 'N/A').toUpperCase(),
                            ),
                            const Divider(height: 16, color: Color(0xFFF3F4F6)),
                            _buildInfoRow(
                              label: 'Referred Role:',
                              value: (item.referredRole ?? item.referred?.role ?? 'N/A').toUpperCase(),
                            ),
                            const Divider(height: 16, color: Color(0xFFF3F4F6)),
                            _buildInfoRow(
                              label: 'Created Timestamp:',
                              value: _formatDate(item.createdAt, dateFmt),
                            ),
                            const Divider(height: 16, color: Color(0xFFF3F4F6)),
                            _buildInfoRow(
                              label: 'Last Updated:',
                              value: _formatDate(item.updatedAt, dateFmt),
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
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    PrimaryButton(
                      label: 'Close',
                      isOutlined: true,
                      width: null,
                      height: 38,
                      textColor: const Color(0xFF374151),
                      borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      borderRadius: BorderRadius.circular(8),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      onPressed: () => Navigator.of(context).pop(),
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
    bool isMonospace = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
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
            fontFamily: isMonospace ? 'monospace' : null,
          ),
        ),
      ],
    );
  }

  Widget _buildPartyCard({
    required String title,
    required AdminReferralPartyUserModel? user,
    required String? fallbackRole,
    required Color badgeBg,
    required Color badgeFg,
    required BuildContext context,
  }) {
    final role = user?.role ?? fallbackRole ?? 'User';
    final profile = user?.profile;
    final fullName = profile?.fullName ?? 'Profile Not Created';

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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  role.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fullName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                user?.email ?? 'No email available',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (user?.referralCode != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Text('Ref Code: ',
                      style:
                          TextStyle(fontSize: 11.5, color: Color(0xFF6B7280))),
                  Text(
                    user!.referralCode!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryNew,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          if (profile?.phone != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.phone_outlined,
                      size: 13, color: Color(0xFF6B7280)),
                  const SizedBox(width: 4),
                  Text(profile!.phone!,
                      style: const TextStyle(
                          fontSize: 11.5, color: Color(0xFF374151))),
                ],
              ),
            ),
          if (profile?.suburb != null || profile?.state != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 13, color: Color(0xFF6B7280)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${profile?.suburb ?? ''}, ${profile?.state ?? ''} ${profile?.postcode ?? ''}',
                      style: const TextStyle(
                          fontSize: 11.5, color: Color(0xFF6B7280)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          if (user != null)
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: user.id));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('User ID copied to clipboard'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              child: Row(
                children: [
                  const Text('ID: ',
                      style:
                          TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
                  Expanded(
                    child: Text(
                      user.id,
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

  Widget _buildInfoRow({
    required String label,
    required String value,
    bool isCopyable = false,
    BuildContext? context,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF6B7280),
          ),
        ),
        if (isCopyable && context != null)
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$value copied to clipboard'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            child: Row(
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryNew,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.copy_rounded,
                    size: 13, color: AppColors.primaryNew),
              ],
            ),
          )
        else
          Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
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
