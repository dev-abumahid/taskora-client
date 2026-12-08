import 'dart:developer';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/cashback_quote_model.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../app/theme/app_dimens.dart';
import '../../../../../../shared/widgets/primary_button.dart';
import '../../../../account_setting/view/mobile/widgets/add_card_web_view.dart';
import '../../../../payment/checkout_repo.dart';
import '../models/payment_data.dart';
import 'label_value_row.dart';

/// Opens the Payment Summary as a Bottom Sheet with ample space for details & discount calculation.
Future<bool?> showPaymentSummaryBottomSheet(
  BuildContext context, {
  required PaymentData summary,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => PaymentSummary(summary: summary),
  );
}

class PaymentSummary extends ConsumerStatefulWidget {
  const PaymentSummary({super.key, required this.summary});

  final PaymentData summary;

  @override
  ConsumerState<PaymentSummary> createState() => _PaymentSummaryState();
}

class _PaymentSummaryState extends ConsumerState<PaymentSummary> {
  bool isPressed = false;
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

  @override
  Widget build(BuildContext context) {
    final quoteAsync = ref.watch(cashbackQuoteProvider(
      widget.summary.isLongTerm ? '' : widget.summary.serviceId,
    ));

    quoteAsync.whenData((quote) {
      if (quote != null) {
        _initCashback(quote);
      }
    });

    final quote = quoteAsync.asData?.value;
    final maxAllowed = quote?.effectiveMaxCashback ?? 0.0;
    final effectiveDiscount = _applyCashback ? _chosenCashback : 0.0;
    final totalPayable = math.max(0.0, widget.summary.acceptedPrice - effectiveDiscount);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimens.radiusXl)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Payment Summary',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => context.pop(),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 22),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Scrollable Details
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Task Details Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          children: [
                            LabelValueRow(label: 'Task', value: widget.summary.title),
                            const SizedBox(height: 10),
                            LabelValueRow(label: 'Provider', value: widget.summary.providerName),
                            const SizedBox(height: 10),
                            LabelValueRow(label: 'Location', value: widget.summary.location),
                            const SizedBox(height: 10),
                            LabelValueRow(label: 'Duration', value: widget.summary.duration),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 2. Reward Cashback Section
                      if (!widget.summary.isLongTerm) ...[
                        _buildRewardCashbackSection(quoteAsync, quote, maxAllowed),
                        const SizedBox(height: 16),
                      ],

                      // 3. Price Breakdown Card
                      Container(
                        padding: const EdgeInsets.all(14),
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
                                  widget.summary.isLongTerm
                                      ? 'Contract Deposit'
                                      : 'Task Price',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  currencyFormat(widget.summary.currency, widget.summary.acceptedPrice),
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),

                            if (_applyCashback && effectiveDiscount > 0) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Cashback Discount',
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          color: const Color(0xFF16A34A),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.discount_outlined, size: 14, color: Color(0xFF16A34A)),
                                    ],
                                  ),
                                  Text(
                                    '-\$${effectiveDiscount.toStringAsFixed(2)}',
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: const Color(0xFF16A34A),
                                    ),
                                  ),
                                ],
                              ),
                            ],

                            const Divider(height: 20),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Payable',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '\$${totalPayable.toStringAsFixed(2)}',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Escrow Info Note
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lock_outline_rounded, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Payment is securely held in escrow via Stripe until the job is verified.',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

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
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFF991B1B),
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
                        const SizedBox(height: 12),
                      ],

                      // Action Button
                      PrimaryButton(
                        label: isPressed
                            ? 'Processing...'
                            : 'Pay \$${totalPayable.toStringAsFixed(2)}',
                        isLoading: isPressed,
                        onPressed: () {
                          if (!isPressed) _fetchCheckoutUrl(totalPayable);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRewardCashbackSection(
    AsyncValue<CashbackQuoteData?> quoteAsync,
    CashbackQuoteData? quote,
    double maxAllowed,
  ) {
    if (widget.summary.isLongTerm) {
      return const SizedBox.shrink();
    }

    if (quoteAsync.isLoading) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const Row(
          children: [
            SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            SizedBox(width: 10),
            Text(
              'Checking reward cashback balance...',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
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
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: const Color(0xFF86EFAC)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Switch row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.card_giftcard_rounded, color: Color(0xFF16A34A), size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Apply Reward Cashback',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: const Color(0xFF14532D),
                        ),
                      ),
                      Text(
                        'Available: \$${availableBal.toStringAsFixed(2)}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF15803D),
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
                        _customAmountController.text = maxAllowed.toStringAsFixed(2);
                      }
                    });
                  },
                ),
              ],
            ),

            if (_applyCashback) ...[
              const SizedBox(height: 8),
              const Divider(height: 1, color: Color(0xFFBBF7D0)),
              const SizedBox(height: 8),

              Text(
                'Max allowed for this task: \$${maxAllowed.toStringAsFixed(2)} (${quote.cashbackUsagePercent.toStringAsFixed(0)}% limit)',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF15803D),
                ),
              ),
              const SizedBox(height: 8),

              // Chips: Max vs Custom
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text('Max (\$${maxAllowed.toStringAsFixed(2)})'),
                    selected: !_isCustomAmountMode,
                    selectedColor: const Color(0xFFDCFCE7),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _isCustomAmountMode = false;
                          _chosenCashback = maxAllowed;
                          _customAmountController.text = maxAllowed.toStringAsFixed(2);
                        });
                      }
                    },
                    labelStyle: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: !_isCustomAmountMode ? const Color(0xFF14532D) : AppColors.textSecondary,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('Custom'),
                    selected: _isCustomAmountMode,
                    selectedColor: const Color(0xFFDCFCE7),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _isCustomAmountMode = true;
                        });
                      }
                    },
                    labelStyle: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _isCustomAmountMode ? const Color(0xFF14532D) : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),

              if (_isCustomAmountMode) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 38,
                        child: TextField(
                          controller: _customAmountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                          ],
                          decoration: InputDecoration(
                            prefixText: '\$ ',
                            prefixStyle: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                            hintText: 'Amount',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFF86EFAC)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFF86EFAC)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFF16A34A), width: 1.5),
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
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      onPressed: () {
                        setState(() {
                          _chosenCashback = maxAllowed;
                          _customAmountController.text = maxAllowed.toStringAsFixed(2);
                        });
                      },
                      child: const Text(
                        'Use Max',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 8),

              // Saving pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF16A34A)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Save \$${_chosenCashback.toStringAsFixed(2)} | Remaining: \$${remainingBal.toStringAsFixed(2)}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF15803D),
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
    final reason = quote?.reason ?? 'No available cashback balance for this payment.';

    return Container(
      padding: const EdgeInsets.all(12),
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
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.account_balance_wallet_outlined, color: AppColors.textSecondary, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reward Cashback: \$${balance.toStringAsFixed(2)}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  reason,
                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _fetchCheckoutUrl(double finalAmount) async {
    setState(() => isPressed = true);

    try {
      final response = await ref.read(checkoutRepoProvider).fetchUrl(
            widget.summary.serviceId,
            applyCashback: _applyCashback,
            cashbackAmount: _applyCashback ? _chosenCashback : null,
            useMaxCashback: !_isCustomAmountMode,
          );

      if (!mounted) return;
      setState(() => isPressed = false);

      response.fold(
        (failure) {
          _showError(failure.message);
        },
        (data) async {
          await _openPaymentPortal(data.data.url);
        },
      );
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => isPressed = false);
      final msg = _extractDioErrorMessage(e, 'Payment failed. Please try again.');
      _showError(msg);
    } catch (e) {
      if (!mounted) return;
      setState(() => isPressed = false);
      _showError('Error: $e');
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    setState(() {
      isPressed = false;
      _errorMessage = msg;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.error, size: 22),
            SizedBox(width: 8),
            Text(
              "Error",
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Text(
          msg,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("OK", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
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

  void _showSnackBar(String msg, {Color color = AppColors.error}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  Future<void> _openPaymentPortal(String url) async {
    final isPaymentSuccess = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => AddCardWebView(url: url),
      ),
    );

    if (isPaymentSuccess == true) {
      log('DEV: $runtimeType: Payment successfully paid!');
      if (mounted) {
        _showSnackBar('Payment successfully paid!', color: AppColors.success);
        context.pop(true);
      }
    } else {
      log('DEV: $runtimeType: Payment failed or cancelled!');
      if (mounted) {
        _showSnackBar('Payment was not completed.');
      }
    }
  }
}
