import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/payment/viewmodel/payment_service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_accept_jobs_cotract.dart/post_accept_jobs_cotract_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/view/web/dialog/accept_offer_contract.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/accept_offer_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<double?> showBasicContractOfferDialog(
  BuildContext context, {
  required bool isLongTerm,
  required String jobId,
  required String taskTitle,
  required String taskLocation,
  required String taskDuration,
  required String taskCategory,
  required double taskOffer,
  required String currency,
}) {
  return showDialog<double>(
    context: context,
    builder: (_) => BasicContractDialog(
      jobId: jobId,
      taskTitle: taskTitle,
      taskLocation: taskLocation,
      taskDuration: taskDuration,
      taskCategory: taskCategory,
      taskOffer: taskOffer,
      currency: currency,
    ),
  );
}

class BasicContractDialog extends ConsumerStatefulWidget {
  final Function(BuildContext context)? onGoBack;
  final Function(BuildContext context)? onGoNext;

  // Job Details
  final String jobId;
  final String taskTitle;
  final String taskLocation;
  final String taskDuration;
  final String taskCategory;
  final double taskOffer;
  final String currency;

  const BasicContractDialog({
    super.key,
    this.onGoBack,
    this.onGoNext,
    required this.jobId,
    required this.taskTitle,
    required this.taskLocation,
    required this.taskDuration,
    required this.taskCategory,
    required this.taskOffer,
    required this.currency,
  });

  @override
  ConsumerState<BasicContractDialog> createState() =>
      _BasicContractDialogState();
}

class _BasicContractDialogState extends ConsumerState<BasicContractDialog> {
  final GlobalKey<ContractFormState> _formKey = GlobalKey<ContractFormState>();

  @override
  Widget build(BuildContext context) {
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
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DialogHeader(title: "Contract Form"),
              const SizedBox(height: AppDimens.xl),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TaskInfoSection(
                        taskTitle: widget.taskTitle,
                        taskLocation: widget.taskLocation,
                        taskDuration: widget.taskDuration,
                        taskCategory: widget.taskCategory,
                        taskOffer: widget.taskOffer,
                        taskOfferCurrency: widget.currency,
                      ),
                      const SizedBox(height: AppDimens.md),
                      ContractForm(
                        key: _formKey,
                        durationMonth: widget.taskDuration.replaceAll(' ', '_'),
                        paymentAmount: widget.taskOffer,
                      ),
                      const SizedBox(height: AppDimens.lg),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.md),
              _Actions(
                formKey: _formKey,
                onGoBack: () {
                  widget.onGoBack?.call(context);
                },
                jobId: widget.jobId,
                onGenerateContract: (request, context) async {
                  try {
                    await ref
                        .read(acceptOfferViewModelProvider.notifier)
                        .acceptOfferContract(request: request);

                    if (context.mounted) {
                      context.pop(request.depositAmount);
                    }
                  } on DioException catch (e) {
                    if (context.mounted) {
                      final errorMessage =
                          e.response?.data?['message']?.toString() ??
                          e.message ??
                          'An unexpected error occurred';

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(errorMessage),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Actions extends ConsumerWidget {
  final VoidCallback? onGoBack;
  final Function(PostAcceptJobsContractRequest request, BuildContext context)?
  onGenerateContract;
  final String jobId;
  final GlobalKey<ContractFormState> formKey;

  const _Actions({
    required this.onGoBack,
    required this.onGenerateContract,
    required this.jobId,
    required this.formKey,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: PrimaryButton(
            label: "Generate Contract",
            isLoading: ref.watch(acceptOfferViewModelProvider).isLoading,
            onPressed: () {
              final formState = formKey.currentState;
              if (formState == null) return;

              if (formState.selectedPaymentFrequency == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Please select payment frequency"),
                  ),
                );
                return;
              }

              final request = PostAcceptJobsContractRequest(
                id: jobId,
                depositAmount:
                    double.tryParse(formState.depositAmountController.text) ??
                    0,
                paymentFrequency: formState.selectedPaymentFrequency!,
                earlyTermination:
                    formState.selectedEarlyTerminationAnswerIndex == 0,
                confidentialityClause:
                    formState.selectedConfidentialityClauseAnswerIndex == 0,
                additionalClause: formState.additionalClauseController.text,
              );
              onGenerateContract?.call(request, context);
            },
            postIcon: Icons.arrow_forward_ios_rounded,
          ),
        ),
      ],
    );
  }
}
