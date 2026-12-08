import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../app/theme/app_dimens.dart';
import '../../../../../../core/utils/view_method.dart';
import '../../../../../../shared/constants/dropdown_data.dart';
import '../../../../../../shared/widgets/custom_text_field.dart';
import '../../../../../../shared/widgets/primary_button.dart';
import '../../../../posted_tasks/model/get_requested_services/get_requested_services_request.dart';
import '../../../../service/active_bidding/view_model/active_bidding_view_model.dart';
import '../../../../service/create_service/view/mobile/create_service_screen.dart';
import '../../../../service_details/viewmodel/service_viewmodel.dart';
import '../../../model/get_bids_list/get_bids_list_response_data.dart';
import '../../../model/post_accept_jobs_cotract.dart/post_accept_jobs_cotract_request.dart';
import '../../../model/post_select_bid/post_select_bid_request.dart';
import '../../../viewmodel/accept_offer_viewmodel.dart';
import '../../../viewmodel/bids_list_viewmodel.dart';
import '../models/payment_data.dart';
import 'bid_summary.dart';
import 'payment_summary.dart';
import 'radio_button_text.dart';
import 'styled_dropdown.dart';

class AcceptOfferForm extends ConsumerStatefulWidget {
  const AcceptOfferForm({super.key, required this.bid});

  final BidsItem bid;

  @override
  ConsumerState<AcceptOfferForm> createState() => _AcceptOfferFormState();
}

class _AcceptOfferFormState extends ConsumerState<AcceptOfferForm> {
  final _depositAmountCtrl = TextEditingController();
  final _additionalInfoCtrl = TextEditingController();

  bool _canCancelContractEarly = false;
  bool _canNotRevealInformation = true;
  bool _hasAdditionalInfo = false;

  String _selectedPaymentFrequency = periodValues.first;

  bool _isPressedOnBtn = false;

  @override
  void initState() {
    super.initState();

    _updateInstallment();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Accept Offer (Multi task)'),
        leading: InkWell(
          child: Icon(Icons.arrow_back_ios_new_rounded),
          onTap: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BidSummary(bid: widget.bid),

                      SizedBox(height: 20),

                      _buildWantToPayDeposit(),

                      _buildHowProviderWillBePaid(),

                      const SizedBox(height: AppDimens.smMd),

                      _buildContractCancelEarly(),

                      const SizedBox(height: AppDimens.smMd),

                      _buildNotRevealConfidentialInformation(),

                      _buildAdditionalInformation(),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              PrimaryButton(
                label: 'Generate Contract',
                isLoading: _isPressedOnBtn,
                onPressed: _onSelectBid,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWantToPayDeposit() {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        FieldLabel(
          label:
              'Do you want to pay a deposit to provider before work commence?',
        ),

        const SizedBox(height: AppDimens.smMd),

        CustomTextField(
          controller: _depositAmountCtrl,
          hint: 'Enter amount',
          keyboardType: TextInputType.number,
          readOnly: true,
          enabled: false,
        ),

        const SizedBox(height: AppDimens.smMd),
      ],
    );
  }

  Widget _buildHowProviderWillBePaid() {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        FieldLabel(label: 'How the provider will be paid?'),
        const SizedBox(height: AppDimens.smMd),

        StyledDropdown(
          options: periodOptions,
          values: periodValues,
          value: _selectedPaymentFrequency,
          onChanged: (v) {
            _selectedPaymentFrequency = v;

            _updateInstallment();
            setState(() {});
          },
        ),

        const SizedBox(height: AppDimens.smMd),

        Text(
          "Any late payments will incur interest at a rate of x% per year on the amount still owing",
          style: GoogleFonts.inter(
            color: AppColors.accent,
            fontWeight: FontWeight.w500,
            fontSize: AppDimens.fontMd,
          ),
        ),
      ],
    );
  }

  Widget _buildContractCancelEarly() {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        FieldLabel(label: 'Can either party end the contact early?'),
        const SizedBox(height: AppDimens.smMd),
        Row(
          mainAxisSize: .max,
          crossAxisAlignment: .center,
          children: [
            Expanded(
              child: RadioButtonText<bool>(
                value: true,
                groupValue: _canCancelContractEarly,
                suffix: 'Yes',
                onChanged: (value) {
                  setState(() => _canCancelContractEarly = value!);
                },
              ),
            ),

            Expanded(
              child: RadioButtonText<bool>(
                value: false,
                groupValue: _canCancelContractEarly,
                suffix: 'No',
                onChanged: (value) {
                  setState(() => _canCancelContractEarly = value!);
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: AppDimens.smMd),

        Text(
          "If either party wants to end the contract early, written notice of 14 days must be given",
          style: GoogleFonts.inter(
            color: AppColors.accent,
            fontWeight: FontWeight.w500,
            fontSize: AppDimens.fontMd,
          ),
        ),
      ],
    );
  }

  Widget _buildNotRevealConfidentialInformation() {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        FieldLabel(
          label:
              'Will the Provider have a duty to not reveal confidential seeker information?',
        ),
        const SizedBox(height: AppDimens.smMd),
        RadioButtonText<bool>(
          value: true,
          groupValue: _canNotRevealInformation,
          suffix: 'Yes, definitely',
          onChanged: (value) {
            setState(() => _canNotRevealInformation = value!);
          },
        ),
      ],
    );
  }

  Widget _buildAdditionalInformation() {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        FieldLabel(label: 'Do you want to include any additional information?'),
        const SizedBox(height: AppDimens.smMd),

        Row(
          mainAxisSize: .max,
          crossAxisAlignment: .center,
          children: [
            Expanded(
              child: RadioButtonText<bool>(
                value: true,
                groupValue: _hasAdditionalInfo,
                suffix: 'Yes',
                onChanged: (value) {
                  setState(() => _hasAdditionalInfo = value!);
                },
              ),
            ),

            Expanded(
              child: RadioButtonText<bool>(
                value: false,
                groupValue: _hasAdditionalInfo,
                suffix: 'No',
                onChanged: (value) {
                  setState(() => _hasAdditionalInfo = value!);
                },
              ),
            ),
          ],
        ),

        if (_hasAdditionalInfo) ...[
          CustomTextField(
            controller: _additionalInfoCtrl,
            hint: 'Write additional clause',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppDimens.smMd),
        ],
      ],
    );
  }

  void _updateInstallment() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final installment = calculateInstallment(
        durationMonths: widget.bid.job.serviceDuration,
        totalAmount: widget.bid.offerPrice,
        frequency: _selectedPaymentFrequency,
      );

      log('DEV: $runtimeType @_updateInstallment => $installment');
      _depositAmountCtrl.text = installment.toStringAsFixed(2);
    });
  }

  Future<void> _onSelectBid() async {
    setState(() => _isPressedOnBtn = true);

    try {
      try {
        await ref
            .read(bidsListViewModelProvider.notifier)
            .selectBid(
              request: PostSelectBidRequest(
                jobID: widget.bid.job.id,
                bidID: widget.bid.id,
              ),
            );
      } on DioException catch (selectErr) {
        final selectMsg =
            selectErr.response?.data?['message']?.toString() ?? '';
        if (!selectMsg.toLowerCase().contains('already been selected')) {
          rethrow;
        }
      }

      await _onGenerateContract();

      ref.invalidate(paginatedBidsProvider);
      ref.invalidate(serviceDetailProvider);

      final request = GetRequestedServicesRequest(
        status: "bidding",
        limit: AppConstants.defaultLimitSize,
      );
      await ref.read(activeBiddingProvider.notifier).fetchServices(request);
    } on DioException catch (e) {
      final msg = e.response?.data['message'];
      log('DEV:: $runtimeType: @_onSelectBid => $msg');
    }
  }

  Future<void> _onGenerateContract() async {
    final request = PostAcceptJobsContractRequest(
      id: widget.bid.job.id,
      depositAmount: double.tryParse(_depositAmountCtrl.text) ?? 0,
      paymentFrequency: _selectedPaymentFrequency,
      earlyTermination: _canCancelContractEarly,
      confidentialityClause: _canNotRevealInformation,
      additionalClause: _additionalInfoCtrl.text.trim(),
    );

    log(request.toBodyJson().toString());

    await ref
        .read(acceptOfferViewModelProvider.notifier)
        .acceptOfferContract(request: request);

    await _showMakePaymentDialog(bid: widget.bid);
  }

  Future<void> _showMakePaymentDialog({required BidsItem bid}) async {
    final summary = PaymentData(
      serviceId: bid.job.id,
      title: bid.job.title,
      providerName: bid.provider.name,
      location: bid.job.location,
      duration: bid.job.serviceDuration,
      currency: bid.currency,
      acceptedPrice: double.tryParse(_depositAmountCtrl.text) ?? 0,
      isLongTerm: bid.job.isLongTerm,
    );

    final isPaid = await showPaymentSummaryBottomSheet(
      context,
      summary: summary,
    );

    if (isPaid == true) {
      log('DEV: $runtimeType: Payment dialog closed!');

      // TODO: @MSA => Show contract download page.

      if (mounted) context.pop();
    }
  }
}
