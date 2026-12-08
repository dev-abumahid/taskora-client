import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/view/web/dialog/accept_offer.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/view/web/dialog/accept_offer_contract.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/view/web/dialog/make_payment.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';

Future<bool?> showAcceptBidOfferDialog(
  BuildContext context, {
  required bool isLongTerm,
  required String jobId,
  required String taskTitle,
  required String taskLocation,
  required String taskDuration,
  required String taskCategory,
  required double taskOffer,
  required String providerId,
  required String providerName,
  required String providerEmail,
  required String providerPhone,
  required double providerRating,
  required String? providerImageUrl,
  required String currency,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => AcceptOfferNavView(
      isLongTerm: isLongTerm,
      jobId: jobId,
      taskTitle: taskTitle,
      taskLocation: taskLocation,
      taskDuration: taskDuration,
      taskCategory: taskCategory,
      taskOffer: taskOffer,
      providerId: providerId,
      providerName: providerName,
      providerEmail: providerEmail,
      providerPhone: providerPhone,
      providerRating: providerRating,
      providerImageUrl: providerImageUrl,
      currency: currency,
    ),
  );
}

class AcceptOfferNavView extends StatelessWidget {
  final bool isLongTerm;
  final String jobId;
  final String taskTitle;
  final String taskLocation;
  final String taskDuration;
  final String taskCategory;
  final double taskOffer;
  final String providerId;
  final String providerName;
  final String providerEmail;
  final String providerPhone;
  final double providerRating;
  final String? providerImageUrl;
  final String currency;

  const AcceptOfferNavView({
    super.key,
    required this.isLongTerm,
    required this.jobId,
    required this.taskTitle,
    required this.taskLocation,
    required this.taskDuration,
    required this.taskCategory,
    required this.taskOffer,
    required this.providerId,
    required this.providerName,
    required this.providerEmail,
    required this.providerPhone,
    required this.providerRating,
    required this.currency,
    this.providerImageUrl,
  });

  void _goNext(BuildContext context) {
    final controller = DefaultTabController.of(context);
    if (controller.index < controller.length - 1) {
      controller.animateTo(controller.index + 1);
    }
  }

  void _goPrevious(BuildContext context) {
    final controller = DefaultTabController.of(context);
    if (controller.index > 0) {
      controller.animateTo(controller.index - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: isLongTerm ? 2 : 1,
      child: Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.mdLg,
          vertical: AppDimens.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 460,
            maxWidth: 580,
            minHeight: 520,
            maxHeight: 760,
          ),
          child: Container(
            padding: const EdgeInsets.all(AppDimens.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DialogHeader(
                  title: isLongTerm ? "Accept Contract Offer" : "Accept Offer",
                ),
                const SizedBox(height: AppDimens.md),
                Expanded(
                  child: TabBarView(
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      AcceptBidOfferDialog(
                        onGoBack: _goPrevious,
                        onGoNext: isLongTerm ? _goNext : null,
                        jobId: jobId,
                        taskTitle: taskTitle,
                        taskLocation: taskLocation,
                        taskDuration: taskDuration,
                        taskCategory: taskCategory,
                        taskOffer: taskOffer,
                        currency: currency,
                        providerId: providerId,
                        providerName: providerName,
                        providerEmail: providerEmail,
                        providerPhone: providerPhone,
                        providerRating: providerRating,
                        providerImageUrl: providerImageUrl,
                        isLongTerm: isLongTerm,
                      ),
                      if (isLongTerm)
                        AcceptBidOfferContractDialog(
                          onGoBack: _goPrevious,
                          onGoNext: (context, depositAmount) {
                            showMakePaymentDialog(
                              context,
                              taskName: taskTitle,
                              providerName: providerName,
                              providerLocation: taskLocation,
                              providerDuration: taskDuration,
                              providerAmount:
                                  depositAmount > 0 ? depositAmount : taskOffer,
                              currency: currency,
                              isLongTerm: isLongTerm,
                              jobId: jobId,
                            );
                          },
                          jobId: jobId,
                          taskTitle: taskTitle,
                          taskLocation: taskLocation,
                          taskDuration: taskDuration,
                          taskCategory: taskCategory,
                          taskOffer: taskOffer,
                          providerId: providerId,
                          providerName: providerName,
                          providerEmail: providerEmail,
                          providerPhone: providerPhone,
                          providerRating: providerRating,
                          providerImageUrl: providerImageUrl,
                          currency: currency,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
