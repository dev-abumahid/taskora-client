import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/payment/view/web/dialog/payment_actions.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/cashback_quote_model.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_payment_checkout/post_payment_checkout_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/accept_offer_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showMakePaymentDialog(
  BuildContext context, {
  required String taskName,
  required String providerName,
  required String providerLocation,
  required String providerDuration,
  required double providerAmount,
  required String currency,
  required bool isLongTerm,
  required String jobId,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => MakePaymentDialog(
      taskName: taskName,
      providerName: providerName,
      providerLocation: providerLocation,
      providerDuration: providerDuration,
      offerAmount: providerAmount,
      currency: currency,
      isLongTerm: isLongTerm,
      jobId: jobId,
    ),
  );
}

class MakePaymentDialog extends ConsumerStatefulWidget {
  final String taskName;
  final String providerName;
  final String providerLocation;
  final String providerDuration;
  final double offerAmount;
  final String currency;
  final String jobId;
  final bool isLongTerm;

  const MakePaymentDialog({
    super.key,
    required this.taskName,
    required this.providerName,
    required this.providerLocation,
    required this.providerDuration,
    required this.offerAmount,
    required this.currency,
    required this.jobId,
    required this.isLongTerm,
  });

  @override
  ConsumerState<MakePaymentDialog> createState() => _MakePaymentDialogState();
}

class _MakePaymentDialogState extends ConsumerState<MakePaymentDialog> {
  bool _applyCashback = false;
  double _chosenCashback = 0.0;
  bool _hasInitializedQuote = false;
  bool _isCustomAmountMode = false;
  bool _isProcessing = false;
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

  Future<void> _handlePayment(double payableAmount) async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final response = await ref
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

      if (response.success == true && response.data.url.isNotEmpty) {
        context.pop(true);

        if (!mounted) return;
        callPaymentGateway(
          context: context,
          jobID: widget.jobId,
          checkoutURL: response.data.url,
          jobType: widget.isLongTerm ? 'contract' : 'single_task',
        );
      } else {
        _showError(
          response.message.isNotEmpty
              ? response.message
              : "Something went wrong while generating checkout session.",
        );
      }
    } on DioException catch (e) {
      final msg = _extractDioErrorMessage(e, "Payment initialization failed.");
      _showError(msg);
    } catch (e) {
      _showError("Payment error: $e");
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    setState(() {
      _errorMessage = msg;
      _isProcessing = false;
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

  @override
  Widget build(BuildContext context) {
    final quoteAsync = ref.watch(cashbackQuoteProvider(widget.isLongTerm ? '' : widget.jobId));

    quoteAsync.whenData((quote) {
      if (quote != null) {
        _initCashback(quote);
      }
    });

    final quote = quoteAsync.asData?.value;
    final maxAllowed = quote?.effectiveMaxCashback ?? 0.0;
    final effectiveDiscount = _applyCashback ? _chosenCashback : 0.0;
    final totalPayable = math.max(0.0, widget.offerAmount - effectiveDiscount);

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 460,
          maxWidth: 560,
          maxHeight: 740,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              const DialogHeader(title: "Payment Checkout"),
              const SizedBox(height: AppDimens.md),

              // Scrollable Details
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Task Details Card
                      _buildTaskDetailsCard(),
                      const SizedBox(height: AppDimens.md),

                      // 2. Reward & Cashback Quote Section
                      if (!widget.isLongTerm) ...[
                        _buildRewardCashbackSection(quoteAsync, quote, maxAllowed),
                        const SizedBox(height: AppDimens.md),
                      ],

                      // 3. Payment Calculation Summary
                      _buildCalculationSummary(effectiveDiscount, totalPayable),
                      const SizedBox(height: AppDimens.md),

                      // 4. Security & Escrow Notice
                      _buildEscrowNotice(),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppDimens.lg),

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
                const SizedBox(height: AppDimens.md),
              ],

              // Bottom Actions
              Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                        ),
                        side: const BorderSide(color: AppColors.cardBorder),
                      ),
                      onPressed: _isProcessing ? null : () => context.pop(),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimens.md),
                  Expanded(
                    flex: 6,
                    child: PrimaryButton(
                      label: _isProcessing
                          ? "Connecting..."
                          : "Pay \$${totalPayable.toStringAsFixed(2)}",
                      isLoading: _isProcessing,
                      onPressed: () => _handlePayment(totalPayable),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskDetailsCard() {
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
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.taskName,
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.sm,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                ),
                child: Text(
                  widget.isLongTerm ? "Contract" : "Single Task",
                  style: const TextStyle(
                    fontSize: AppDimens.fontXs,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.sm),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: AppDimens.sm),
          _buildInfoRow(
            icon: Icons.person_outline_rounded,
            label: "Provider",
            value: widget.providerName,
          ),
          const SizedBox(height: 6),
          _buildInfoRow(
            icon: Icons.location_on_outlined,
            label: "Location",
            value: widget.providerLocation,
          ),
          const SizedBox(height: 6),
          _buildInfoRow(
            icon: Icons.schedule_rounded,
            label: "Duration",
            value: widget.providerDuration,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(
          "$label: ",
          style: const TextStyle(
            fontSize: AppDimens.fontSm,
            color: AppColors.textSecondary,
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

  Widget _buildRewardCashbackSection(
    AsyncValue<CashbackQuoteData?> quoteAsync,
    CashbackQuoteData? quote,
    double maxAllowed,
  ) {
    if (widget.isLongTerm) {
      return const SizedBox.shrink();
    }

    if (quoteAsync.isLoading) {
      return Container(
        padding: const EdgeInsets.all(AppDimens.md),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: AppDimens.md),
            Text(
              "Checking available reward cashback...",
              style: TextStyle(
                fontSize: AppDimens.fontSm,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    // If eligible and has usable cashback
    if (quote != null && quote.canApplyCashback) {
      final availableBal = quote.availableBalance;
      final remainingBal = math.max(
        0.0,
        availableBal - (_applyCashback ? _chosenCashback : 0.0),
      );

      return Container(
        padding: const EdgeInsets.all(AppDimens.md),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4), // Emerald soft green
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: const Color(0xFF86EFAC)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top toggle row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                  ),
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    color: Color(0xFF16A34A),
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppDimens.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Use Reward Cashback",
                        style: TextStyle(
                          fontSize: AppDimens.fontSmMd,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14532D),
                        ),
                      ),
                      Text(
                        "Available balance: \$${availableBal.toStringAsFixed(2)}",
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
              const SizedBox(height: AppDimens.sm),
              const Divider(height: 1, color: Color(0xFFBBF7D0)),
              const SizedBox(height: AppDimens.sm),

              Text(
                "You can use up to \$${maxAllowed.toStringAsFixed(2)} (${quote.cashbackUsagePercent.toStringAsFixed(0)}% max limit of \$${quote.jobPrice.toStringAsFixed(2)})",
                style: const TextStyle(
                  fontSize: AppDimens.fontXs,
                  color: Color(0xFF15803D),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppDimens.sm),

              // Selection mode chips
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
                    label: const Text("Custom Amount"),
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
                const SizedBox(height: AppDimens.sm),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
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
                              color: AppColors.textPrimary,
                            ),
                            hintText: "Enter amount",
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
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
                    const SizedBox(width: AppDimens.sm),
                    TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFDCFCE7),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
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

              const SizedBox(height: AppDimens.sm),
              // Feedback pill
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
                        "You save \$${_chosenCashback.toStringAsFixed(2)}! Remaining wallet balance: \$${remainingBal.toStringAsFixed(2)}",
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

    // Not eligible or balance is 0
    final balance = quote?.availableBalance ?? 0.0;
    final reason =
        quote?.reason ?? "No available cashback balance for this payment.";

    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppColors.textSecondary,
              size: 20,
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
      padding: const EdgeInsets.all(AppDimens.md),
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
              Text(
                widget.isLongTerm ? "Contract Deposit" : "Task Offer Price",
                style: const TextStyle(
                  fontSize: AppDimens.fontSm,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                currencyFormat(widget.currency, widget.offerAmount),
                style: const TextStyle(
                  fontSize: AppDimens.fontSm,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          if (_applyCashback && discount > 0) ...[
            const SizedBox(height: 8),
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
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total Amount Due",
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                "\$${totalPayable.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: AppDimens.fontLg,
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

  Widget _buildEscrowNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.textSecondary),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              "Escrow Protection: Payment is held safely via Stripe and released to the provider only when you verify task completion.",
              style: TextStyle(
                fontSize: AppDimens.fontXs,
                color: AppColors.textSecondary,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
