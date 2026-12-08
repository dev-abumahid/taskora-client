// report_action_dialog.dart

import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showReportActionDialog(
  BuildContext context, {
  required String title,
  required String inputLabel,
  required String actionLabel,
  required Future<void> Function(String)
  onAction, // Updated to return Future<void>
  Color actionColor = AppColors.primary,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => ReportActionDialog(
      title: title,
      inputLabel: inputLabel,
      actionLabel: actionLabel,
      onAction: onAction,
      actionColor: actionColor,
    ),
  );
}

class ReportActionDialog extends StatefulWidget {
  final String title;
  final String inputLabel;
  final String actionLabel;
  final Future<void> Function(String)
  onAction; // Updated to return Future<void>
  final Color actionColor;

  const ReportActionDialog({
    super.key,
    required this.title,
    required this.inputLabel,
    required this.actionLabel,
    required this.onAction,
    this.actionColor = AppColors.primary,
  });

  @override
  State<ReportActionDialog> createState() => _ReportActionDialogState();
}

class _ReportActionDialogState extends State<ReportActionDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleAction() async {
    setState(() => _isLoading = true);
    try {
      await widget.onAction(_controller.text);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) Navigator.pop(context, false); // Exit dialog on error
      rethrow; // Rethrow exception to parent screen
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: Container(
        width: 630,
        padding: const EdgeInsets.all(AppDimens.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DialogHeader(title: widget.title),
            const SizedBox(height: AppDimens.md),
            CustomInputBox(
              controller: _controller,
              labelText: widget.inputLabel,
              border: BorderSide(color: AppColors.cardBorder),
              maxLines: 4,
              hintText: "Write a reason...",
            ),
            const SizedBox(height: AppDimens.md),
            Row(
              spacing: AppDimens.md,
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: "Go Back",
                    isOutlined: true,
                    textColor: AppColors.textPrimary,
                    borderSide: BorderSide(color: AppColors.textSecondary),
                    onPressed: _isLoading
                        ? () {}
                        : () => Navigator.pop(context, false),
                  ),
                ),
                Expanded(
                  child: PrimaryButton(
                    label: widget.actionLabel,
                    color: widget.actionColor,
                    onPressed: _isLoading ? () {} : _handleAction,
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
