import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class RejectVerificationDialog extends StatefulWidget {
  const RejectVerificationDialog({super.key});

  @override
  State<RejectVerificationDialog> createState() =>
      _RejectVerificationDialogState();
}

class _RejectVerificationDialogState extends State<RejectVerificationDialog> {
  String? _selectedReason;
  final _noteController = TextEditingController();

  final Map<String, String> _reasons = {
    'INCOMPLETE_DOCUMENTS': 'Incomplete documents',
    'DOCUMENT_NOT_VALID': 'Document not valid',
    'SUSPECTED_FRAUD': 'Suspected fraud',
    'OTHER': 'Other',
  };

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isOtherSelected = _selectedReason == 'OTHER';

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      backgroundColor: Colors.white,
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(AppDimens.xl),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cancel, color: Colors.red),
                const SizedBox(width: AppDimens.sm),
                const Text(
                  "Reject Verification?",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.lg),
            const Text(
              "Select a reason",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppDimens.sm),
            ..._reasons.entries.map((entry) {
              return Material(
                color: Colors.transparent,
                child: RadioListTile<String>(
                  title: Text(entry.value),
                  value: entry.key,
                  groupValue: _selectedReason,
                  onChanged: (value) {
                    setState(() {
                      _selectedReason = value;
                      if (value != 'OTHER') {
                        _noteController.clear();
                      }
                    });
                  },
                  activeColor: Colors.red,
                  contentPadding: EdgeInsets.zero,
                  visualDensity: const VisualDensity(
                    horizontal: -4,
                    vertical: -4,
                  ),
                ),
              );
            }),
            const SizedBox(height: AppDimens.lg),
            if (isOtherSelected) ...[
              const Text(
                "Reason for Rejection",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppDimens.sm),
              TextField(
                controller: _noteController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: isOtherSelected
                      ? "Write a reason..."
                      : "Select 'Other' to write a reason",
                  fillColor: isOtherSelected
                      ? Colors.transparent
                      : Colors.grey.shade100,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                    borderSide: BorderSide(
                      color: AppColors.cardBorder.withOpacity(0.5),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppDimens.xl),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: "Cancel",
                    onPressed: () => Navigator.of(context).pop(),
                    isOutlined: true,
                    borderSide: const BorderSide(color: Colors.grey),
                    textColor: Colors.black,
                  ),
                ),
                const SizedBox(width: AppDimens.md),
                Expanded(
                  child: PrimaryButton(
                    label: "Reject",
                    onPressed: _selectedReason == null
                        ? () {}
                        : () {
                            Navigator.of(context).pop({
                              'reason': _selectedReason!,
                              'note': _noteController.text,
                            });
                          },
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
