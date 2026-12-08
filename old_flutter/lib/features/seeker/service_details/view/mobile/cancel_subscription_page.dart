import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class _CancelReasonItem {
  final String label;
  final String value;
  const _CancelReasonItem({required this.label, required this.value});
}

class CancelSubscriptionPage extends ConsumerStatefulWidget {
  final String serviceId;
  const CancelSubscriptionPage({super.key, required this.serviceId});

  @override
  ConsumerState<CancelSubscriptionPage> createState() =>
      _CancelSubscriptionPageState();
}

class _CancelSubscriptionPageState
    extends ConsumerState<CancelSubscriptionPage> {
  final _reasonController = TextEditingController();
  final _selectedRadioIndex = ValueNotifier<int>(-1);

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
      label: "Communication issues with provider",
      value: "communication_issues_with_provider_2",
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
    _selectedRadioIndex.dispose();
    super.dispose();
  }

  void _submit() {
    if (_selectedRadioIndex.value == -1) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a reason.')));
      return;
    }

    if (_reasons[_selectedRadioIndex.value].value == "other" &&
        _reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide more details for "Other".'),
        ),
      );
      return;
    }
    final reason = _reasons[_selectedRadioIndex.value].value;
    try {
      ref
          .read(serviceDetailViewModelProvider.notifier)
          .onCancelSubscriptionClicked(
            serviceId: widget.serviceId,
            reason: reason,
            customReason: _reasonController.text,
          );
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(serviceDetailViewModelProvider);

    ref.listen<AsyncValue<void>>(serviceDetailViewModelProvider, (
      previous,
      next,
    ) {
      next.whenOrNull(
        data: (_) {
          if (mounted) context.pop(true);
        },
        error: (error, _) {
          String errorMessage = 'An error occurred.';
          if (error is DioException &&
              (error.response?.statusCode == 400 ||
                  error.response?.statusCode == 404)) {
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
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(errorMessage)));
        },
      );
    });

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const SecondaryAppBar(title: 'Cancel Subscription'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.screenHPadding,
            vertical: AppDimens.screenVPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Please provide the reason for the cancel subscription request so we can assist you better.',
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppDimens.lg),
              const _WarningBox(),
              const SizedBox(height: AppDimens.xl),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Cancellation Reasons",
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppDimens.fontLg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppDimens.sm),
                  ValueListenableBuilder<int>(
                    valueListenable: _selectedRadioIndex,
                    builder: (context, selectedIndex, _) {
                      return Column(
                        children: [
                          RadioGroup<int>(
                            groupValue: selectedIndex,
                            onChanged: (val) =>
                                _selectedRadioIndex.value = val ?? -1,
                            child: Column(
                              children: List.generate(_reasons.length, (index) {
                                return InkWell(
                                  onTap: () =>
                                      _selectedRadioIndex.value = index,
                                  child: _RadioOption(
                                    label: _reasons[index].label,
                                    value: index,
                                  ),
                                );
                              }),
                            ),
                          ),
                          if (selectedIndex != -1 &&
                              _reasons[selectedIndex].value == "other") ...[
                            const SizedBox(height: AppDimens.md),
                            PrimaryTextFormField(
                              controller: _reasonController,
                              hint: 'Write a reason...',
                              maxLines: 5,
                              fillColor: Colors.transparent,
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.xl2),
              PrimaryButton(
                label: 'Submit',
                isLoading: state.isLoading,
                onPressed: _submit,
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
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.05),
        border: Border.all(width: 1, color: AppColors.accent.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.access_time_filled,
            color: AppColors.accent,
            size: 24,
          ),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "Important",
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: AppDimens.xs),
                Text(
                  "To terminate your subscription, a minimum 14-day notice period is required",
                  style: TextStyle(
                    fontSize: AppDimens.fontSmMd,
                    color: AppColors.textSecondary,
                    height: 1.4,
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

class _RadioOption extends StatelessWidget {
  final String label;
  final int value;

  const _RadioOption({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.xs),
      child: Row(
        children: [
          Radio<int>(
            value: value,
            activeColor: const Color.fromRGBO(217, 53, 51, 1),
            visualDensity: const VisualDensity(
              horizontal: VisualDensity.minimumDensity,
              vertical: VisualDensity.minimumDensity,
            ),
          ),
          const SizedBox(width: AppDimens.sm),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppDimens.fontMd,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
