import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_fraud_flag_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/viewmodel/admin_referral_fraud_flags_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showFraudFlagReviewDialog({
  required BuildContext context,
  required AdminReferralFraudFlagItemModel item,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => FraudFlagReviewDialog(item: item),
  );
}

class FraudFlagReviewDialog extends ConsumerStatefulWidget {
  final AdminReferralFraudFlagItemModel item;

  const FraudFlagReviewDialog({super.key, required this.item});

  @override
  ConsumerState<FraudFlagReviewDialog> createState() =>
      _FraudFlagReviewDialogState();
}

class _FraudFlagReviewDialogState
    extends ConsumerState<FraudFlagReviewDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _noteCtrl;

  // Decision: 'cleared' or 'confirmed'
  String _selectedStatus = 'cleared';
  bool _unholdReward = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final existingNote = widget.item.details?.resolutionNote ?? '';
    _noteCtrl = TextEditingController(text: existingNote);
    if (widget.item.status == 'confirmed') {
      _selectedStatus = 'confirmed';
      _unholdReward = false;
    } else {
      _selectedStatus = 'cleared';
      _unholdReward = true;
    }
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _onStatusChanged(String status) {
    setState(() {
      _selectedStatus = status;
      if (status == 'cleared') {
        _unholdReward = true;
      } else {
        _unholdReward = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isClear = _selectedStatus == 'cleared';
    final actionColor =
        isClear ? const Color(0xFF059669) : const Color(0xFFDC2626);
    final softBgColor =
        isClear ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2);
    final borderColor =
        isClear ? const Color(0xFFA7F3D0) : const Color(0xFFFECACA);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 16, 16),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: softBgColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: borderColor),
                      ),
                      child: Icon(
                        isClear
                            ? Icons.verified_user_outlined
                            : Icons.gavel_rounded,
                        color: actionColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Review Fraud Flag',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111827),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Audit and resolve flagged referral interaction',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(false),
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

              // Content Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      // Context Flag Info Card
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      'Rule Triggered: ',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Color(0xFF6B7280),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      item.rule
                                          .replaceAll('_', ' ')
                                          .toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _getRiskBgColor(item.riskLevel),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                        color: _getRiskBorderColor(
                                            item.riskLevel)),
                                  ),
                                  child: Text(
                                    '${item.riskLevel.toUpperCase()} RISK',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color:
                                          _getRiskTextColor(item.riskLevel),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.person_outline_rounded,
                                    size: 15, color: Color(0xFF6B7280)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'User: ${item.user?.email ?? 'Unknown'}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF374151),
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            if (item.relatedUser != null) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.compare_arrows_rounded,
                                      size: 15, color: Color(0xFF6B7280)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Matched with: ${item.relatedUser!.email}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: Color(0xFF6B7280),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Decision Selector Title
                      const Text(
                        'Audit Decision *',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Two Decision Cards: Clear Flag vs Confirm Fraud
                      Row(
                        children: [
                          Expanded(
                            child: _buildDecisionCard(
                              status: 'cleared',
                              title: 'Clear Flag',
                              subtitle: 'False alarm / legitimate activity',
                              icon: Icons.check_circle_rounded,
                              activeColor: const Color(0xFF059669),
                              activeBg: const Color(0xFFECFDF5),
                              isSelected: isClear,
                              onTap: () => _onStatusChanged('cleared'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDecisionCard(
                              status: 'confirmed',
                              title: 'Confirm Fraud',
                              subtitle: 'Rule violation / invalid referral',
                              icon: Icons.cancel_rounded,
                              activeColor: const Color(0xFFDC2626),
                              activeBg: const Color(0xFFFEF2F2),
                              isSelected: !isClear,
                              onTap: () => _onStatusChanged('confirmed'),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Resolution Note Field
                      const Text(
                        'Resolution Note *',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _noteCtrl,
                        maxLines: 3,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Resolution note is required for the audit trail';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          hintText: isClear
                              ? 'e.g. Identity verified via customer support. Shared device explained.'
                              : 'e.g. Confirmed duplicate account self-referral through IP and payment card match.',
                          hintStyle: const TextStyle(
                              fontSize: 12.5, color: Color(0xFF9CA3AF)),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide:
                                const BorderSide(color: Color(0xFFD1D5DB)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide:
                                const BorderSide(color: Color(0xFFD1D5DB)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide:
                                BorderSide(color: actionColor, width: 1.5),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide:
                                const BorderSide(color: Color(0xFFEF4444)),
                          ),
                        ),
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF111827)),
                      ),
                    ],
                  ),
                ),
                ),
              ),

              // Modal Footer
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                decoration: const BoxDecoration(
                  color: Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  border: Border(
                    top: BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    PrimaryButton(
                      label: 'Cancel',
                      isOutlined: true,
                      width: null,
                      height: 38,
                      textColor: const Color(0xFF374151),
                      borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      borderRadius: BorderRadius.circular(8),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(false),
                    ),
                    const SizedBox(width: 12),
                    PrimaryButton(
                      label: isClear ? 'Submit Resolution (Clear)' : 'Submit Resolution (Confirm)',
                      width: null,
                      height: 38,
                      color: actionColor,
                      textColor: Colors.white,
                      prefixIcon: isClear
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      isLoading: _isSubmitting,
                      borderRadius: BorderRadius.circular(8),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      onPressed: _isSubmitting ? null : _submitReview,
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

  Widget _buildDecisionCard({
    required String status,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color activeColor,
    required Color activeBg,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected ? activeBg : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? activeColor : const Color(0xFFE5E7EB),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon,
                      size: 18,
                      color: isSelected
                          ? activeColor
                          : const Color(0xFF9CA3AF)),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? activeColor
                          : const Color(0xFF111827),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitReview() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final notifier =
          ref.read(adminReferralFraudFlagsViewModelProvider.notifier);
      await notifier.reviewFraudFlag(
        widget.item.id,
        status: _selectedStatus,
        resolutionNote: _noteCtrl.text.trim(),
        unholdReward: _unholdReward,
      );

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Resolution failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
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
}
