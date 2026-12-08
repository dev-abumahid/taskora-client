import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_accept_jobs_cotract.dart/post_accept_jobs_cotract_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_select_bid/post_select_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/accept_offer_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/bids_list_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_multi_switch.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/star_rating.dart';

class AcceptBidOfferContractDialog extends ConsumerStatefulWidget {
  final Function(BuildContext context)? onGoBack;
  final void Function(BuildContext context, double depositAmount)? onGoNext;

  // Job Details
  final String jobId;
  final String taskTitle;
  final String taskLocation;
  final String taskDuration;
  final String taskCategory;
  final double taskOffer;
  final String currency;

  // Provider Details
  final String providerId;
  final String providerName;
  final String providerEmail;
  final String providerPhone;
  final double providerRating;
  final String? providerImageUrl;

  const AcceptBidOfferContractDialog({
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
    required this.providerId,
    required this.providerName,
    required this.providerEmail,
    required this.providerPhone,
    required this.providerRating,
    this.providerImageUrl,
  });

  @override
  ConsumerState<AcceptBidOfferContractDialog> createState() =>
      _AcceptBidOfferContractDialogState();
}

class _AcceptBidOfferContractDialogState
    extends ConsumerState<AcceptBidOfferContractDialog> {
  final GlobalKey<ContractFormState> _formKey = GlobalKey<ContractFormState>();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                _ProfileInfoBox(
                  imageUrl: widget.providerImageUrl,
                  providerName: widget.providerName,
                  providerEmail: widget.providerEmail,
                  providerRating: widget.providerRating,
                ),
                SizedBox(height: AppDimens.md),
                TaskInfoSection(
                  taskTitle: widget.taskTitle,
                  taskLocation: widget.taskLocation,
                  taskDuration: widget.taskDuration,
                  taskCategory: widget.taskCategory,
                  taskOffer: widget.taskOffer,
                  taskOfferCurrency: widget.currency,
                ),
                SizedBox(height: AppDimens.md),
                ContractForm(
                  key: _formKey,
                  durationMonth: widget.taskDuration,
                  paymentAmount: widget.taskOffer,
                ),
                SizedBox(height: AppDimens.lg),
              ],
            ),
          ),
        ),
        _Actions(
          formKey: _formKey,
          onGoBack: () {
            widget.onGoBack?.call(context);
          },
          jobId: widget.jobId,
          onGenerateContract: (request, context) async {
            try {
              try {
                await ref
                    .read(bidsListViewModelProvider.notifier)
                    .selectBid(
                      request: PostSelectBidRequest(
                        jobID: widget.jobId,
                        bidID: widget.providerId,
                      ),
                    );
              } on DioException catch (selectErr) {
                final selectMsg =
                    selectErr.response?.data?['message']?.toString() ?? '';
                if (!selectMsg.toLowerCase().contains('already been selected')) {
                  rethrow;
                }
              }

              await ref
                  .read(acceptOfferViewModelProvider.notifier)
                  .acceptOfferContract(request: request);

              if (context.mounted) {
                context.pop(true);
                widget.onGoNext?.call(context, request.depositAmount);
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
    );
  }
}

class _ProfileInfoBox extends StatelessWidget {
  final String? imageUrl;
  final String providerName;
  final String providerEmail;
  final String? providerPhone;
  final double providerRating;

  const _ProfileInfoBox({
    this.imageUrl,
    required this.providerName,
    required this.providerEmail,
    this.providerPhone,
    required this.providerRating,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppDimens.md,
      children: [
        ProfilePic(
          imageUrl: imageUrl ?? "",
          width: 60,
          height: 60,
          imageCircular: true,
          placeholder: providerName,
        ),
        Text(
          providerName,
          style: const TextStyle(
            fontSize: AppDimens.fontMd,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        Row(
          spacing: AppDimens.sm,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [const Icon(Icons.email_outlined), Text(providerEmail)],
        ),
        if (providerPhone != null)
          Row(
            spacing: AppDimens.sm,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.call_outlined),
              Text(providerPhone ?? "N/A"),
            ],
          ),
        Row(
          spacing: AppDimens.sm,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimens.sm,
                vertical: AppDimens.xxs,
              ),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              ),
              child: Text(
                providerRating.toStringAsFixed(1),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            StarRating(rating: providerRating, maxStars: 5),
          ],
        ),
      ],
    );
  }
}

class TaskInfoSection extends StatelessWidget {
  final String taskTitle;
  final String taskLocation;
  final String taskDuration;
  final String taskCategory;
  final double taskOffer;
  final String taskOfferCurrency;

  const TaskInfoSection({
    required this.taskTitle,
    required this.taskLocation,
    required this.taskDuration,
    required this.taskCategory,
    required this.taskOffer,
    required this.taskOfferCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.md,
      children: [
        Text(
          taskTitle,
          style: const TextStyle(
            fontSize: AppDimens.fontMd,
            fontWeight: FontWeight.w600,
            color: AppColors.accent,
          ),
        ),
        if (isMobileOrTablet) ...[
          _taskInfoRow(title: "Location", value: taskLocation),
          _taskInfoRow(title: "Duration", value: taskDuration),
          _taskInfoRow(title: "Category", value: taskCategory),
          _taskInfoRow(
            title: "Offer",
            value: currencyFormat(taskOfferCurrency, taskOffer),
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: _taskInfoRow(title: "Location", value: taskLocation),
              ),
              Expanded(
                child: _taskInfoRow(title: "Duration", value: taskDuration),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: _taskInfoRow(title: "Category", value: taskCategory),
              ),
              Expanded(
                child: _taskInfoRow(
                  title: "Offer",
                  value: currencyFormat(taskOfferCurrency, taskOffer),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

Widget _taskInfoRow({required String title, required String value}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 100,
        child: Text(
          title,
          style: TextStyle(
            fontSize: AppDimens.fontSm,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
      ),
      Expanded(
        child: Text(
          value,
          softWrap: true,
          style: TextStyle(
            fontSize: AppDimens.fontSm,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    ],
  );
}

class ContractForm extends StatefulWidget {
  final String durationMonth;
  final double paymentAmount;
  const ContractForm({
    super.key,
    required this.durationMonth,
    required this.paymentAmount,
  });

  @override
  State<ContractForm> createState() => ContractFormState();
}

class ContractFormState extends State<ContractForm> {
  String? selectedPaymentFrequency;
  int selectedEarlyTerminationAnswerIndex = -1;
  int selectedConfidentialityClauseAnswerIndex = 0;
  int selectedAdditionalInputAnswerIndex = 0;
  final TextEditingController depositAmountController = TextEditingController();
  final TextEditingController additionalClauseController =
      TextEditingController();

  static int getNumberOfPeriods(String frequency, String durationString) {
    final int durationMonths = int.parse(durationString.split('_').first);

    switch (frequency.toLowerCase()) {
      case 'weekly':
        return durationMonths * 4;

      case 'fortnightly':
        return durationMonths * 2;

      case 'monthly':
        return durationMonths * 1;

      default:
        throw ArgumentError('Unsupported payment frequency: $frequency');
    }
  }

  static double calculateInstallment({
    required double totalAmount,
    required String durationMonths,
    required String frequency,
  }) {
    final int periods = getNumberOfPeriods(frequency, durationMonths);

    if (periods <= 0) {
      throw ArgumentError('Calculated periods must be greater than zero.');
    }

    return totalAmount / periods;
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    // Responsive font size & text color configuration for inputs
    final double labelTextSize = isMobileOrTablet
        ? AppDimens.fontMd
        : AppDimens.fontLg;
    final Color labelTextColor = AppColors.textPrimary;

    return Column(
      spacing: AppDimens.md,
      children: [
        CustomInputBox(
          labelText:
              "You have to pay a deposit to provider before work commence",
          controller: depositAmountController,
          labelTextColor: labelTextColor,
          labelTextSize: labelTextSize,
          enabled: false,
          hintText: "Enter payment",
          border: BorderSide(color: AppColors.cardBorder),
          borderRadius: AppDimens.radiusMd,
        ),
        SizedBox(height: AppDimens.sm),
        CustomComboBox(
          labelText: "How the provider will be paid?",
          labelTextColor: labelTextColor,
          labelTextSize: labelTextSize,
          hintText: "Select Duration",
          border: BorderSide(color: AppColors.cardBorder),
          borderRadius: AppDimens.radiusMd,
          selectedIndex: selectedPaymentFrequency != null
              ? const [
                  "weekly",
                  "fortnightly",
                  "monthly",
                ].indexOf(selectedPaymentFrequency!)
              : -1,
          items: const [
            DropdownMenuItem(value: "weekly", child: Text("Weekly")),
            DropdownMenuItem(value: "fortnightly", child: Text("Fortnightly")),
            DropdownMenuItem(value: "monthly", child: Text("Monthly")),
          ],
          onChanged: (index) {
            final values = ["weekly", "fortnightly", "monthly"];
            setState(() {
              selectedPaymentFrequency = values[index];
              depositAmountController.text = calculateInstallment(
                durationMonths: widget.durationMonth,
                totalAmount: widget.paymentAmount,
                frequency: values[index],
              ).toStringAsFixed(2);
            });
          },
        ),
        Text(
          "Any late payments will incur interest at a rate of x% per year on the amount still owing",
          style: TextStyle(
            color: AppColors.accent,
            fontSize: isMobileOrTablet ? AppDimens.fontSm : AppDimens.fontMd,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: AppDimens.sm),
        CustomMultiRadio(
          labelText: "Can either party end the contact early?",
          labelTextColor: labelTextColor,
          labelTextSize: labelTextSize,
          options: ["Yes", "No"],
          orientation: Orientation.landscape,
          selectedIndex: selectedEarlyTerminationAnswerIndex,
          onChanged: (index) {
            setState(() {
              selectedEarlyTerminationAnswerIndex = index;
            });
          },
        ),
        Text(
          "If either party wants to end the contract early, written notice of 14 days must be given",
          style: TextStyle(
            color: AppColors.accent,
            fontSize: isMobileOrTablet ? AppDimens.fontSm : AppDimens.fontMd,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: AppDimens.sm),
        CustomMultiRadio(
          labelText:
              "Will the Provider have a duty to not reveal confidential seeker information?",
          labelTextColor: labelTextColor,
          labelTextSize: labelTextSize,
          options: ["Yes, definitely"],
          orientation: Orientation.landscape,
          selectedIndex: selectedConfidentialityClauseAnswerIndex,
          onChanged: (index) {
            setState(() {
              selectedConfidentialityClauseAnswerIndex = index;
            });
          },
        ),
        SizedBox(height: AppDimens.sm),
        CustomMultiRadio(
          labelText: "Do you want to include any additional information?",
          labelTextColor: labelTextColor,
          labelTextSize: labelTextSize,
          options: ["Yes", "No"],
          orientation: Orientation.landscape,
          selectedIndex: selectedAdditionalInputAnswerIndex,
          onChanged: (index) {
            setState(() {
              selectedAdditionalInputAnswerIndex = index;
            });
          },
        ),
        CustomInputBox(
          controller: additionalClauseController,
          labelTextColor: labelTextColor,
          labelTextSize: labelTextSize,
          enabled: selectedAdditionalInputAnswerIndex == 0,
          hintText: "write additional Clause",
          border: BorderSide(color: AppColors.cardBorder),
          borderRadius: AppDimens.radiusMd,
        ),
      ],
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
    final bool isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    final Widget backButton = PrimaryButton(
      label: "Go Back",
      onPressed: () {
        onGoBack?.call();
      },
      isOutlined: true,
      textColor: AppColors.textSecondary,
      borderSide: BorderSide(color: AppColors.cardBorder, width: 1),
    );

    final Widget generateButton = PrimaryButton(
      label: "Generate Contract",
      isLoading: ref.watch(acceptOfferViewModelProvider).isLoading,
      onPressed: () {
        final formState = formKey.currentState;
        if (formState == null) return;

        if (formState.selectedPaymentFrequency == null) {
          print("Please select payment frequency");
          return;
        }

        final request = PostAcceptJobsContractRequest(
          id: jobId,
          depositAmount:
              double.tryParse(formState.depositAmountController.text) ?? 0,
          paymentFrequency: formState.selectedPaymentFrequency!,
          earlyTermination: formState.selectedEarlyTerminationAnswerIndex == 0,
          confidentialityClause:
              formState.selectedConfidentialityClauseAnswerIndex == 0,
          additionalClause: formState.additionalClauseController.text,
        );
        onGenerateContract?.call(request, context);
      },
      postIcon: Icons.arrow_forward_ios_rounded,
    );

    if (isMobileOrTablet) {
      return Column(
        spacing: AppDimens.md,
        children: [
          SizedBox(width: double.infinity, child: generateButton),
          SizedBox(width: double.infinity, child: backButton),
        ],
      );
    }

    return Row(
      spacing: AppDimens.mdLg,
      children: [
        Expanded(child: backButton),
        Expanded(child: generateButton),
      ],
    );
  }
}
