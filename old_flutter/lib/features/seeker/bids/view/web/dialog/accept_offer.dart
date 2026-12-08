import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/payment/view/web/dialog/payment_actions.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/cashback_quote_model.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_payment_checkout/post_payment_checkout_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_select_bid/post_select_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/accept_offer_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/bids_list_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/viewmodel/requested_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/star_rating.dart';

class AcceptBidOfferDialog extends ConsumerStatefulWidget {
  final Function(BuildContext context)? onGoBack;
  final Function(BuildContext context)? onGoNext;

  final String jobId;
  final String taskTitle;
  final String taskLocation;
  final String taskDuration;
  final String taskCategory;
  final double taskOffer;
  final String currency;
  final String providerId;
  final String providerName;
  final String providerEmail;
  final String? providerPhone;
  final double providerRating;
  final String? providerImageUrl;
  final bool isLongTerm;

  const AcceptBidOfferDialog({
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
    this.providerPhone,
    required this.providerRating,
    required this.isLongTerm,
    this.providerImageUrl,
  });

  @override
  ConsumerState<AcceptBidOfferDialog> createState() =>
      _AcceptBidOfferDialogState();
}

class _AcceptBidOfferDialogState extends ConsumerState<AcceptBidOfferDialog> {
  bool _isPayLaterLoading = false;
  bool _isPayNowLoading = false;
  bool _applyCashback = false;
  double _chosenCashback = 0.0;
  bool _hasInitializedQuote = false;
  bool _isCustomAmountMode = false;
  String? _errorMessage;
  final TextEditingController _customAmountController = TextEditingController();

  @override
  void dispose() {
    _customAmountController.dispose();
    super.dispose();
  }

  void _initCashback(CashbackQuoteData quote) {
    if (_hasInitializedQuote) return;
    _hasInitializedQuote = true;

    if (quote.canApplyCashback) {
      _applyCashback = true;
      _chosenCashback = quote.effectiveMaxCashback;
      _customAmountController.text = _chosenCashback.toStringAsFixed(2);
    } else {
      _applyCashback = false;
      _chosenCashback = 0.0;
    }
  }

  void _onAmountChanged(String val, double maxAllowed) {
    final parsed = double.tryParse(val) ?? 0.0;
    if (parsed > maxAllowed) {
      setState(() {
        _chosenCashback = maxAllowed;
        _customAmountController.text = maxAllowed.toStringAsFixed(2);
      });
    } else if (parsed < 0) {
      setState(() {
        _chosenCashback = 0.0;
      });
    } else {
      setState(() {
        _chosenCashback = parsed;
      });
    }
  }

  Future<void> _onPayLater() async {
    if (_isPayLaterLoading || _isPayNowLoading) return;
    setState(() {
      _isPayLaterLoading = true;
      _errorMessage = null;
    });

    try {
      if (!mounted) return;
      _handleSelectSuccess(isPayNow: false);
    } catch (e) {
      _showError("Error: $e");
    } finally {
      if (mounted) {
        setState(() => _isPayLaterLoading = false);
      }
    }
  }

  Future<void> _onPayNow(double totalPayable) async {
    if (_isPayLaterLoading || _isPayNowLoading) return;

    if (widget.isLongTerm) {
      // Long-term contract: advance to next tab
      widget.onGoNext?.call(context);
      return;
    }

    setState(() {
      _isPayNowLoading = true;
      _errorMessage = null;
    });

    try {
      // 1. Invalidate active bidding list so that this job moves from bidding to payments
      ref.invalidate(paginatedRequestedServicesProvider('bidding'));
      ref.read(paginatedRequestedServicesProvider('bidding').notifier).refresh();

      // 2. Request Stripe checkout with cashback applied
      final checkoutResponse = await ref
          .read(acceptOfferViewModelProvider.notifier)
          .getStripePaymentCheckout(
            request: PostPaymentCheckoutRequest(
              id: widget.jobId,
              applyCashback: _applyCashback,
              cashbackAmount: _applyCashback ? _chosenCashback : null,
              useMaxCashback: !_isCustomAmountMode,
            ),
          );

      if (!mounted) return;

      if (checkoutResponse.success == true &&
          checkoutResponse.data.url.isNotEmpty) {
        Navigator.of(context).pop(true);

        if (!mounted) return;
        callPaymentGateway(
          context: context,
          jobID: widget.jobId,
          checkoutURL: checkoutResponse.data.url,
          jobType: 'single_task',
        );
      } else {
        _showError(
          checkoutResponse.message.isNotEmpty
              ? checkoutResponse.message
              : "Failed to initialize payment gateway.",
        );
      }
    } on DioException catch (e) {
      final msg = _extractDioErrorMessage(e, "Payment initialization failed.");
      _showError(msg);
    } catch (e) {
      _showError("Payment error: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isPayNowLoading = false;
        });
      }
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    setState(() {
      _errorMessage = msg;
      _isPayLaterLoading = false;
      _isPayNowLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _extractDioErrorMessage(
    DioException e, [
    String fallback = "Request failed.",
  ]) {
    final data = e.response?.data;
    if (data is Map) {
      if (data['message'] != null) {
        if (data['message'] is List) {
          return (data['message'] as List).join(', ');
        }
        final msg = data['message'].toString().trim();
        if (msg.isNotEmpty) return msg;
      }
      if (data['errors'] != null &&
          data['errors'] is List &&
          (data['errors'] as List).isNotEmpty) {
        return (data['errors'] as List).join(', ');
      }
      if (data['error'] != null) {
        return data['error'].toString();
      }
    } else if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    } else if (e.message != null && e.message!.isNotEmpty) {
      return e.message!;
    }
    return fallback;
  }

  void _handleSelectSuccess({required bool isPayNow}) {
    // 1. Invalidate active bidding list so that this job disappears from active biddings:
    ref.invalidate(paginatedRequestedServicesProvider('bidding'));
    ref.read(paginatedRequestedServicesProvider('bidding').notifier).refresh();

    // 2. Also refresh bids list
    ref.read(bidsListViewModelProvider.notifier).refresh(widget.jobId);

    // 3. Pop with true
    if (mounted) {
      Navigator.of(context).pop(true);
      if (!isPayNow) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Provider selected successfully! You can complete payment later from Payments.",
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quoteAsync = ref.watch(cashbackQuoteProvider(widget.jobId));
    quoteAsync.whenData((quote) {
      if (quote != null) {
        _initCashback(quote);
      }
    });

    final quote = quoteAsync.asData?.value;
    final maxAllowed = quote?.effectiveMaxCashback ?? 0.0;
    final effectiveDiscount =
        (!widget.isLongTerm && _applyCashback) ? _chosenCashback : 0.0;
    final totalPayable = math.max(0.0, widget.taskOffer - effectiveDiscount);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Profile Info Box (Existing Information)
                _ProfileInfoBox(
                  imageUrl: widget.providerImageUrl,
                  providerName: widget.providerName,
                  providerEmail: widget.providerEmail,
                  providerPhone: widget.providerPhone,
                  providerRating: widget.providerRating,
                ),
                const SizedBox(height: AppDimens.md),

                // 2. Task Info Section (Existing Information)
                _TaskInfoSection(
                  taskTitle: widget.taskTitle,
                  taskLocation: widget.taskLocation,
                  taskCategory: widget.taskCategory,
                  taskDuration: widget.taskDuration,
                  taskOffer: widget.taskOffer,
                  currency: widget.currency,
                ),
                const SizedBox(height: AppDimens.md),

                // 3. Reward Cashback Discount Section (Single Task only)
                if (!widget.isLongTerm) ...[
                  _buildRewardCashbackSection(quoteAsync, quote, maxAllowed),
                  const SizedBox(height: AppDimens.md),

                  // 4. Payment Calculation Summary
                  _buildCalculationSummary(effectiveDiscount, totalPayable),
                  const SizedBox(height: AppDimens.md),
                ],

                // 5. Notice
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.md,
                    vertical: AppDimens.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.08),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.3),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 16, color: AppColors.accent),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          "Selecting Pay Now/Pay Later will select this bidder for the service",
                          style: TextStyle(
                            fontSize: AppDimens.fontSm,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.md),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppDimens.sm),

        if (_errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFF87171)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.error,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Color(0xFF991B1B),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => setState(() => _errorMessage = null),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      color: Color(0xFF991B1B),
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.sm),
        ],

        // Action Buttons with in-button loading
        _Actions(
          isPayLaterLoading: _isPayLaterLoading,
          isPayNowLoading: _isPayNowLoading,
          isLongTerm: widget.isLongTerm,
          payNowLabel: widget.isLongTerm
              ? "Next: Contract"
              : "Pay \$${totalPayable.toStringAsFixed(2)} Now",
          onPayLater: _onPayLater,
          onPayNow: () => _onPayNow(totalPayable),
        ),
      ],
    );
  }

  Widget _buildRewardCashbackSection(
    AsyncValue<CashbackQuoteData?> quoteAsync,
    CashbackQuoteData? quote,
    double maxAllowed,
  ) {
    if (quoteAsync.isLoading) {
      return Container(
        padding: const EdgeInsets.all(AppDimens.smMd),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: AppDimens.md),
            Text(
              "Checking available reward cashback...",
              style: TextStyle(
                fontSize: AppDimens.fontXs,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (quote != null && quote.canApplyCashback) {
      final availableBal = quote.availableBalance;
      final remainingBal = math.max(
        0.0,
        availableBal - (_applyCashback ? _chosenCashback : 0.0),
      );

      return Container(
        padding: const EdgeInsets.all(AppDimens.md),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: const Color(0xFF86EFAC)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                  ),
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    color: Color(0xFF16A34A),
                    size: 18,
                  ),
                ),
                const SizedBox(width: AppDimens.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Apply Reward Cashback",
                        style: TextStyle(
                          fontSize: AppDimens.fontSm,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14532D),
                        ),
                      ),
                      Text(
                        "Available: \$${availableBal.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: AppDimens.fontXs,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: _applyCashback,
                  activeThumbColor: const Color(0xFF16A34A),
                  activeTrackColor: const Color(0xFFBBF7D0),
                  onChanged: (val) {
                    setState(() {
                      _applyCashback = val;
                      if (val && _chosenCashback == 0) {
                        _chosenCashback = maxAllowed;
                        _customAmountController.text =
                            maxAllowed.toStringAsFixed(2);
                      }
                    });
                  },
                ),
              ],
            ),

            if (_applyCashback) ...[
              const SizedBox(height: AppDimens.xs),
              const Divider(height: 1, color: Color(0xFFBBF7D0)),
              const SizedBox(height: AppDimens.xs),

              Text(
                "Max allowed for this task: \$${maxAllowed.toStringAsFixed(2)} (${quote.cashbackUsagePercent.toStringAsFixed(0)}% limit)",
                style: const TextStyle(
                  fontSize: AppDimens.fontXs,
                  color: Color(0xFF15803D),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),

              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text("Max (\$${maxAllowed.toStringAsFixed(2)})"),
                    selected: !_isCustomAmountMode,
                    selectedColor: const Color(0xFFDCFCE7),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _isCustomAmountMode = false;
                          _chosenCashback = maxAllowed;
                          _customAmountController.text =
                              maxAllowed.toStringAsFixed(2);
                        });
                      }
                    },
                    labelStyle: TextStyle(
                      fontSize: AppDimens.fontXs,
                      fontWeight: FontWeight.w600,
                      color: !_isCustomAmountMode
                          ? const Color(0xFF14532D)
                          : AppColors.textSecondary,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text("Custom"),
                    selected: _isCustomAmountMode,
                    selectedColor: const Color(0xFFDCFCE7),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _isCustomAmountMode = true;
                        });
                      }
                    },
                    labelStyle: TextStyle(
                      fontSize: AppDimens.fontXs,
                      fontWeight: FontWeight.w600,
                      color: _isCustomAmountMode
                          ? const Color(0xFF14532D)
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),

              if (_isCustomAmountMode) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 36,
                        child: TextField(
                          controller: _customAmountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'),
                            ),
                          ],
                          decoration: InputDecoration(
                            prefixText: "\$ ",
                            prefixStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                            hintText: "Amount",
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimens.radiusSm,
                              ),
                              borderSide: const BorderSide(
                                color: Color(0xFF86EFAC),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimens.radiusSm,
                              ),
                              borderSide: const BorderSide(
                                color: Color(0xFF86EFAC),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimens.radiusSm,
                              ),
                              borderSide: const BorderSide(
                                color: Color(0xFF16A34A),
                                width: 1.5,
                              ),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          onChanged: (val) => _onAmountChanged(val, maxAllowed),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFDCFCE7),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          _chosenCashback = maxAllowed;
                          _customAmountController.text =
                              maxAllowed.toStringAsFixed(2);
                        });
                      },
                      child: const Text(
                        "Use Max",
                        style: TextStyle(
                          fontSize: AppDimens.fontXs,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: Color(0xFF16A34A),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "Save \$${_chosenCashback.toStringAsFixed(2)} | Remaining balance: \$${remainingBal.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: AppDimens.fontXs,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    final balance = quote?.availableBalance ?? 0.0;
    final reason =
        quote?.reason ?? "No available cashback balance for this payment.";

    return Container(
      padding: const EdgeInsets.all(AppDimens.smMd),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppColors.textSecondary,
              size: 18,
            ),
          ),
          const SizedBox(width: AppDimens.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Reward Cashback: \$${balance.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: AppDimens.fontSm,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  reason,
                  style: const TextStyle(
                    fontSize: AppDimens.fontXs,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculationSummary(double discount, double totalPayable) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.smMd),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Offer Amount",
                style: TextStyle(
                  fontSize: AppDimens.fontSm,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                currencyFormat(widget.currency, widget.taskOffer),
                style: const TextStyle(
                  fontSize: AppDimens.fontSm,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          if (_applyCashback && discount > 0) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Text(
                      "Cashback Discount",
                      style: TextStyle(
                        fontSize: AppDimens.fontSm,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.discount_outlined,
                      size: 14,
                      color: Color(0xFF16A34A),
                    ),
                  ],
                ),
                Text(
                  "-\$${discount.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: AppDimens.fontSm,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF16A34A),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total Amount Due",
                style: TextStyle(
                  fontSize: AppDimens.fontSmMd,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                "\$${totalPayable.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: AppDimens.fontMd,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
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
      children: [
        ProfilePic(
          imageUrl: imageUrl ?? "",
          placeholder: providerName,
          width: 80,
          height: 80,
          imageCircular: true,
        ),
        const SizedBox(height: 8),
        Text(
          providerName,
          style: const TextStyle(
            fontSize: AppDimens.fontLg,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.email_outlined, size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              providerEmail,
              style: const TextStyle(
                fontSize: AppDimens.fontSm,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        if (providerPhone != null && providerPhone!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.call_outlined, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                providerPhone!,
                style: const TextStyle(
                  fontSize: AppDimens.fontSm,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.sm,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              ),
              child: Text(
                providerRating.toStringAsFixed(1),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
            StarRating(rating: providerRating, maxStars: 5, size: 14),
          ],
        ),
      ],
    );
  }
}

class _TaskInfoSection extends StatelessWidget {
  final String taskTitle;
  final String taskLocation;
  final String taskCategory;
  final String taskDuration;
  final double taskOffer;
  final String currency;

  const _TaskInfoSection({
    required this.taskTitle,
    required this.taskLocation,
    required this.taskCategory,
    required this.taskDuration,
    required this.taskOffer,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            taskTitle,
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 8),
          _taskInfoRow(title: "Location", value: taskLocation),
          const SizedBox(height: 4),
          _taskInfoRow(title: "Category", value: taskCategory),
          const SizedBox(height: 4),
          _taskInfoRow(title: "Duration", value: taskDuration),
          const SizedBox(height: 4),
          _taskInfoRow(
            title: "Offer",
            value: currencyFormat(currency, taskOffer),
          ),
        ],
      ),
    );
  }

  Widget _taskInfoRow({required String title, required String value}) {
    return Row(
      children: [
        SizedBox(
          width: 85,
          child: Text(
            title,
            style: const TextStyle(
              fontSize: AppDimens.fontSm,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: AppDimens.fontSm,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  final bool isPayLaterLoading;
  final bool isPayNowLoading;
  final bool isLongTerm;
  final String payNowLabel;
  final VoidCallback? onPayNow;
  final VoidCallback? onPayLater;

  const _Actions({
    required this.isPayLaterLoading,
    required this.isPayNowLoading,
    required this.isLongTerm,
    required this.payNowLabel,
    required this.onPayNow,
    required this.onPayLater,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PrimaryButton(
            label: "Pay Later",
            isLoading: isPayLaterLoading,
            onPressed: () {
              if (!isPayLaterLoading && !isPayNowLoading) {
                onPayLater?.call();
              }
            },
            isOutlined: true,
            textColor: AppColors.textSecondary,
            borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
          ),
        ),
        const SizedBox(width: AppDimens.md),
        Expanded(
          child: PrimaryButton(
            label: payNowLabel,
            isLoading: isPayNowLoading,
            onPressed: () {
              if (!isPayLaterLoading && !isPayNowLoading) {
                onPayNow?.call();
              }
            },
            postIcon: isLongTerm ? Icons.arrow_forward_ios_rounded : null,
          ),
        ),
      ],
    );
  }
}
