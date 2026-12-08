import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_multi_switch.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showCancelSubscriptionDialog(BuildContext context, String jobID) {
  return showDialog<bool>(
    context: context,
    builder: (_) => CancelSubscriptionDialog(jobID: jobID),
  );
}

class _CancelReasonItem {
  final String label;
  final String value;
  const _CancelReasonItem({required this.label, required this.value});
}

class CancelSubscriptionDialog extends ConsumerStatefulWidget {
  final String jobID;
  const CancelSubscriptionDialog({super.key, required this.jobID});

  @override
  ConsumerState<CancelSubscriptionDialog> createState() =>
      _CancelSubscriptionDialogState();
}

class _CancelSubscriptionDialogState
    extends ConsumerState<CancelSubscriptionDialog> {
  final TextEditingController _reasonController = TextEditingController();
  int _selectedRadioIndex = -1;

  static const List<_CancelReasonItem> _reasons = [
    _CancelReasonItem(
      label: "Service quality did not meet expectations",
      value: "service_quality_not_met",
    ),
    _CancelReasonItem(
      label: "Tasks were not completed properly",
      value: "tasks_not_completed_properly",
    ),
    _CancelReasonItem(
      label: "Communication issues with provider",
      value: "communication_issues_with_provider",
    ),
    _CancelReasonItem(
      label: "Provider unprofessional behavior",
      value: "provider_unprofessional_behavior",
    ),
    _CancelReasonItem(
      label: "Moving to a new location",
      value: "moving_to_new_location",
    ),
    _CancelReasonItem(label: "Other", value: "other"),
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(serviceDetailViewModelProvider);

    // Single source of truth for UI state response (Success & Failure)
    ref.listen<AsyncValue<void>>(serviceDetailViewModelProvider, (
      previous,
      next,
    ) {
      next.whenOrNull(
        data: (_) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Subscription cancelled successfully"),
              backgroundColor: Colors.green,
            ),
          );
          context.pop(true);
        },
        error: (error, _) {
          if (!mounted) return;
          String errorMessage = 'An error occurred.';

          if (error is DioException) {
            final message = error.response?.data?['message'];
            if (message is String) {
              errorMessage = message;
            } else if (message is List && message.isNotEmpty) {
              errorMessage = message.join(', ');
            } else if (error.message != null) {
              errorMessage = error.message!;
            }
          } else {
            errorMessage = error.toString().replaceFirst(
              RegExp(r'^Exception:\s*'),
              '',
            );
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.redAccent,
            ),
          );
          context.pop(false);
        },
      );
    });

    return Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppDimens.mdLg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 400,
          maxWidth: 512,
          minHeight: 500,
          maxHeight: 720,
        ),
        child: Container(
          width: 500,
          height: 600,
          padding: const EdgeInsets.all(AppDimens.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DialogHeader(
                title: "Cancel Subscription",
                subtitle:
                    "Please provide the reason for the cancel subscription request so we can assist you better.",
                showSubtitle: true,
              ),
              SizedBox(height: AppDimens.md),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _WarningBox(),
                      SizedBox(height: AppDimens.lg),
                      _ReasonSection(
                        options: _reasons.map((e) => e.label).toList(),
                        selectedIndex: _selectedRadioIndex,
                        controller: _reasonController,
                        onChanged: (index) {
                          setState(() => _selectedRadioIndex = index);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: AppDimens.md),
              _Actions(
                isLoading: state.isLoading,
                onSubmit: () {
                  if (_selectedRadioIndex == -1) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select a reason.')),
                    );
                    return;
                  }

                  if (_reasons[_selectedRadioIndex].value == "other" &&
                      _reasonController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please provide more details for "Other".',
                        ),
                      ),
                    );
                    return;
                  }

                  final reason = _reasons[_selectedRadioIndex].value;
                  ref
                      .read(serviceDetailViewModelProvider.notifier)
                      .onCancelSubscriptionClicked(
                        serviceId: widget.jobID,
                        reason: reason,
                        customReason: _reasonController.text,
                      );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WarningBox extends StatelessWidget {
  const _WarningBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimens.mdLg,
        vertical: AppDimens.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        border: Border.all(width: 1, color: AppColors.accent),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Row(
        spacing: AppDimens.md,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.access_time_filled, color: AppColors.accent),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppDimens.xs,
              children: [
                Text(
                  "Important",
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "To terminate your subscription, a minimum 14-day notice period is required",
                  style: TextStyle(
                    fontSize: AppDimens.fontSm,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonSection extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final TextEditingController controller;
  final ValueChanged<int> onChanged;

  const _ReasonSection({
    required this.options,
    required this.selectedIndex,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: const Color(0x61E8E8E8),
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.md,
        children: [
          Text(
            "Cancellation Reasons",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppDimens.fontLg,
              fontWeight: FontWeight.w500,
            ),
          ),
          CustomMultiRadio(
            options: options,
            selectedIndex: selectedIndex,
            orientation: Orientation.portrait,
            onChanged: onChanged,
            radioColor: const Color.fromRGBO(217, 53, 51, 1),
          ),
          CustomInputBox(
            controller: controller,
            hintText: "Write a reason",
            borderRadius: AppDimens.radiusLg,
            border: BorderSide(color: AppColors.cardBorder, width: 1),
            backgroundColor: Colors.transparent,
            maxLines: 5,
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  final VoidCallback onSubmit;
  final bool isLoading;

  const _Actions({required this.onSubmit, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobile(context);

    final cancelButton = PrimaryButton(
      label: "Cancel",
      onPressed: () {
        context.pop();
      },
      isOutlined: true,
      textColor: AppColors.textSecondary,
      borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
    );

    final submitButton = PrimaryButton(
      label: "Submit Request",
      postIcon: Icons.arrow_forward_ios,
      isLoading: isLoading,
      onPressed: onSubmit,
    );

    return Flex(
      direction: isMobile ? Axis.vertical : Axis.horizontal,
      spacing: AppDimens.mdLg,
      crossAxisAlignment: isMobile
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        isMobile ? cancelButton : Expanded(child: cancelButton),
        isMobile ? submitButton : Expanded(child: submitButton),
      ],
    );
  }
}
