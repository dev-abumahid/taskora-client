import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_multi_switch.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_star_rating.dart';

Future<bool?> showLeaveAReviewDialog(
  BuildContext context, {
  required String jobID,
  required String providerName,
  required String serviceName,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => LeaveAReviewDialog(
      jobID: jobID,
      providerName: providerName,
      serviceName: serviceName,
    ),
  );
}

class LeaveAReviewDialog extends ConsumerStatefulWidget {
  final String jobID;
  final String providerName;
  final String serviceName;

  const LeaveAReviewDialog({
    super.key,
    required this.jobID,
    required this.providerName,
    required this.serviceName,
  });

  @override
  ConsumerState<LeaveAReviewDialog> createState() => _LeaveAReviewDialogState();
}

class _LeaveAReviewDialogState extends ConsumerState<LeaveAReviewDialog> {
  int _selectedDeliveredBudget = -1;
  int _selectedDeliveredOnTime = -1;
  int _rating = 5;
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_selectedDeliveredBudget == -1 || _selectedDeliveredOnTime == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer both questions.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Hand off execution to the ViewModel; ref.listen handles UI updates
    await ref
        .read(serviceDetailViewModelProvider.notifier)
        .onLeaveAReviewClicked(
          serviceId: widget.jobID,
          rating: _rating,
          deliveredOnBudget: _selectedDeliveredBudget == 0,
          deliveredOnTime: _selectedDeliveredOnTime == 0,
          comment: _commentController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(serviceDetailViewModelProvider);

    ref.listen<AsyncValue<void>>(serviceDetailViewModelProvider, (
      previous,
      next,
    ) {
      if (previous == next) return;

      next.whenOrNull(
        data: (_) {
          if (previous is AsyncLoading && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Review submitted successfully!'),
                backgroundColor: Colors.green,
              ),
            );
            context.pop(true);
          }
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
            } else {
              errorMessage = error.message ?? error.toString();
            }
          } else {
            errorMessage = error.toString();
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppDimens.mdLg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 400,
          maxWidth: 512,
          maxHeight: 720,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppDimens.md),
          child: Column(
            spacing: AppDimens.sm,
            mainAxisSize: MainAxisSize.min,
            children: [
              DialogHeader(
                title: "Leave A Review",
                showSubtitle: true,
                subWidget: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                    children: [
                      const TextSpan(text: "Rate "),
                      TextSpan(
                        text: widget.providerName,
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const TextSpan(text: " for the project "),
                      TextSpan(
                        text: widget.serviceName,
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Flexible(
                child: _ReviewForm(
                  budgetIndex: _selectedDeliveredBudget,
                  timeIndex: _selectedDeliveredOnTime,
                  rating: _rating,
                  controller: _commentController,
                  onBudgetChanged: (index) =>
                      setState(() => _selectedDeliveredBudget = index),
                  onTimeChanged: (index) =>
                      setState(() => _selectedDeliveredOnTime = index),
                  onRatingChanged: (newRating) =>
                      setState(() => _rating = newRating),
                ),
              ),
              _Actions(onSubmit: _submitReview, isLoading: state.isLoading),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewForm extends StatelessWidget {
  final int budgetIndex;
  final int timeIndex;
  final int rating;
  final TextEditingController controller;
  final ValueChanged<int> onBudgetChanged;
  final ValueChanged<int> onTimeChanged;
  final ValueChanged<int> onRatingChanged;

  const _ReviewForm({
    required this.budgetIndex,
    required this.timeIndex,
    required this.rating,
    required this.controller,
    required this.onBudgetChanged,
    required this.onTimeChanged,
    required this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.sm),
      child: Column(
        spacing: AppDimens.sm,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomMultiRadio(
            labelText: "Was this delivered on budget?",
            labelTextColor: AppColors.textPrimary,
            labelTextSize: AppDimens.fontMd,
            options: const ["Yes", "No"],
            orientation: Orientation.landscape,
            selectedIndex: budgetIndex,
            onChanged: onBudgetChanged,
          ),
          CustomMultiRadio(
            labelText: "Was this delivered on time?",
            labelTextColor: AppColors.textPrimary,
            labelTextSize: AppDimens.fontMd,
            options: const ["Yes", "No"],
            orientation: Orientation.landscape,
            selectedIndex: timeIndex,
            onChanged: onTimeChanged,
          ),
          LabelledWidget(
            label: "Your Rating",
            labelColor: AppColors.textPrimary,
            labelFontSize: AppDimens.fontMd,
            child: CustomStarRating(
              rating: rating,
              size: 20,
              onChanged: onRatingChanged,
            ),
          ),
          const SizedBox(height: AppDimens.xs),
          CustomInputBox(
            controller: controller,
            hintText: "Comment...",
            maxLines: 4,
            fontSize: AppDimens.fontMd,
            border: const BorderSide(color: AppColors.cardBorder, width: 1),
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
      onPressed: () => context.pop(),
      isOutlined: true,
      textColor: AppColors.textSecondary,
      borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
    );

    final submitButton = PrimaryButton(
      label: "Leave A Review",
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
