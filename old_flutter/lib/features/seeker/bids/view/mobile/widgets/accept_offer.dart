import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/cashback_quote_model.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/star_rating.dart';

import '../../../../account_setting/view/mobile/widgets/add_card_web_view.dart';
import '../../../../payment/checkout_repo.dart';
import '../../../../posted_tasks/viewmodel/requested_services_viewmodel.dart';
import '../../../../service/active_bidding/view_model/active_bidding_view_model.dart';
import '../../../../service_details/viewmodel/service_viewmodel.dart';
import '../../../model/get_bids_list/get_bids_list_response_data.dart';
import '../../../model/post_select_bid/post_select_bid_request.dart';
import '../../../viewmodel/bids_list_viewmodel.dart';

/// Shows the Accept Offer BottomSheet for Mobile
Future<bool?> showAcceptOfferBottomSheet(
  BuildContext context, {
  required BidsItem bid,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => AcceptOffer(bid: bid),
  );
}

class AcceptOffer extends ConsumerStatefulWidget {
  const AcceptOffer({super.key, required this.bid});

  final BidsItem bid;

  @override
  ConsumerState<AcceptOffer> createState() => _AcceptOfferState();
}

class _AcceptOfferState extends ConsumerState<AcceptOffer> {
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

  @override
  Widget build(BuildContext context) {
    final quoteAsync =
        ref.watch(cashbackQuoteProvider(widget.bid.job.id));

    quoteAsync.whenData((quote) {
      if (quote != null) {
        _initCashback(quote);
      }
    });

    final quote = quoteAsync.asData?.value;
    final offerPrice = widget.bid.offerPrice;
    final maxAllowed = quote?.effectiveMaxCashback ?? 0.0;
    final effectiveDiscount =
        _applyCashback ? math.min(_chosenCashback, maxAllowed) : 0.0;
    final totalPayable = math.max(0.0, offerPrice - effectiveDiscount);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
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
                    'Accept Offer',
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
                      child: Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Scrollable Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Profile Info
                    _buildProfileInfo(widget.bid),

                    const SizedBox(height: 16),

                    // 2. Task Details
                    _buildTaskInfo(widget.bid),

                    const SizedBox(height: 16),

                    // 3. Reward Cashback Discount
                    _buildRewardCashbackSection(quoteAsync, quote, maxAllowed),

                    const SizedBox(height: 16),

                    // 4. Payment Calculation Breakdown
                    _buildPaymentBreakdown(
                      offerPrice,
                      effectiveDiscount,
                      totalPayable,
                    ),

                    const SizedBox(height: 16),

                    // 5. Notice Banner
                    _buildNoticeBanner(),

                    const SizedBox(height: 16),

                    // Error Alert Banner (if API returned an error)
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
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
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF991B1B),
                                  fontSize: 13,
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
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    const SizedBox(height: 4),

                    // 6. Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'Pay Later',
                            isOutlined: true,
                            isLoading: _isPayLaterLoading,
                            textColor: AppColors.textSecondary,
                            borderSide: const BorderSide(
                              color: AppColors.cardBorder,
                              width: 1,
                            ),
                            onPressed: () {
                              if (!_isPayLaterLoading && !_isPayNowLoading) {
                                _onPayLater();
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PrimaryButton(
                            label: _isPayNowLoading
                                ? 'Connecting...'
                                : 'Pay \$${totalPayable.toStringAsFixed(2)}',
                            isLoading: _isPayNowLoading,
                            onPressed: () {
                              if (!_isPayLaterLoading && !_isPayNowLoading) {
                                _onPayNow(totalPayable);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 1. Profile Info Widget
  // ==========================================
  Widget _buildProfileInfo(BidsItem bid) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          ProfilePic(
            imageUrl: bid.provider.avatarUrl ?? "",
            placeholder: bid.provider.name.isNotEmpty
                ? bid.provider.name
                : (bid.provider.email ?? 'U'),
            width: 70,
            height: 70,
            imageCircular: true,
          ),
          const SizedBox(height: 8),
          Text(
            bid.provider.name,
            style: GoogleFonts.inter(
              fontSize: AppDimens.fontLg,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (bid.provider.email != null && bid.provider.email!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.email_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  bid.provider.email!,
                  style: GoogleFonts.inter(
                    fontSize: 12,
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                child: Text(
                  bid.provider.avgRating.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StarRating(rating: bid.provider.avgRating, maxStars: 5, size: 14),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 2. Task Details Widget
  // ==========================================
  Widget _buildTaskInfo(BidsItem bid) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            bid.job.title,
            style: GoogleFonts.inter(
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
          _taskInfoRow(title: "Location", value: bid.job.location),
          const SizedBox(height: 4),
          _taskInfoRow(title: "Category", value: bid.job.category),
          const SizedBox(height: 4),
          _taskInfoRow(title: "Duration", value: bid.job.serviceDuration),
          const SizedBox(height: 4),
          _taskInfoRow(
            title: "Offer",
            value: currencyFormat(bid.currency, bid.offerPrice),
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
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // 3. Reward Cashback Section
  // ==========================================
  Widget _buildRewardCashbackSection(
    AsyncValue<CashbackQuoteData?> quoteAsync,
    CashbackQuoteData? quote,
    double maxAllowed,
  ) {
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
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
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
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    color: Color(0xFF16A34A),
                    size: 18,
                  ),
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
                        'Available: \$${availableBal.toStringAsFixed(2)} (Max: \$${maxAllowed.toStringAsFixed(2)})',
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
                      if (val) {
                        if (!_isCustomAmountMode || _chosenCashback == 0) {
                          _chosenCashback = maxAllowed;
                          _customAmountController.text =
                              maxAllowed.toStringAsFixed(2);
                        }
                      }
                    });
                  },
                ),
              ],
            ),

            if (_applyCashback) ...[
              const SizedBox(height: 10),
              const Divider(height: 1, color: Color(0xFFBBF7D0)),
              const SizedBox(height: 10),

              // Option pills: Full Max vs Custom
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isCustomAmountMode = false;
                          _chosenCashback = maxAllowed;
                          _customAmountController.text =
                              maxAllowed.toStringAsFixed(2);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: !_isCustomAmountMode
                              ? const Color(0xFF16A34A)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF16A34A)),
                        ),
                        child: Center(
                          child: Text(
                            'Use Max (\$${maxAllowed.toStringAsFixed(2)})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: !_isCustomAmountMode
                                  ? Colors.white
                                  : const Color(0xFF15803D),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isCustomAmountMode = true;
                          _customAmountController.text =
                              _chosenCashback.toStringAsFixed(2);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _isCustomAmountMode
                              ? const Color(0xFF16A34A)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF16A34A)),
                        ),
                        child: Center(
                          child: Text(
                            'Custom Amount',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _isCustomAmountMode
                                  ? Colors.white
                                  : const Color(0xFF15803D),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (_isCustomAmountMode) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: TextField(
                          controller: _customAmountController,
                          keyboardType: const TextInputKeyTypeWithDecimal(),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            prefixText: '\$ ',
                            prefixStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: Color(0xFF86EFAC)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: Color(0xFF86EFAC)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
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
                          horizontal: 12,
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
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: Color(0xFF16A34A),
                    ),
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
    final reason =
        quote?.reason ?? 'No available cashback balance for this payment.';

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
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppColors.textSecondary,
              size: 18,
            ),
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
                  style: GoogleFonts.inter(
                    fontSize: 11,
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

  // ==========================================
  // 4. Payment Calculation Breakdown
  // ==========================================
  Widget _buildPaymentBreakdown(
    double offerPrice,
    double effectiveDiscount,
    double totalPayable,
  ) {
    return Container(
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
                'Service Fee',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                currencyFormat(widget.bid.currency, offerPrice),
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
                    const Icon(
                      Icons.discount_outlined,
                      size: 14,
                      color: Color(0xFF16A34A),
                    ),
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
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Payable',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '\$${totalPayable.toStringAsFixed(2)}',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 5. Notice Banner
  // ==========================================
  Widget _buildNoticeBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.08),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: AppColors.accent,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              "Selecting Pay Now/ Pay Later will select this bidder for the service",
              style: TextStyle(
                fontSize: 12,
                color: AppColors.accent,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 6. Action Handlers
  // ==========================================
  Future<void> _onPayLater() async {
    if (_isPayLaterLoading || _isPayNowLoading) return;
    setState(() {
      _isPayLaterLoading = true;
      _errorMessage = null;
    });

    try {
      _handleSelectSuccess();
    } catch (e) {
      _showError("Error: $e");
    } finally {
      if (mounted) {
        setState(() => _isPayLaterLoading = false);
      }
    }
  }

  void _handleSelectSuccess() {
    ref.invalidate(paginatedBidsProvider(widget.bid.job.id));
    ref.invalidate(serviceDetailProvider(widget.bid.job.id));
    ref.invalidate(activeBiddingProvider);
    ref.invalidate(paginatedRequestedServicesProvider('bidding'));

    if (!mounted) return;
    setState(() => _isPayLaterLoading = false);
    context.pop(true);
    _showSnackBar(
      "Bidder selected! You can complete payment later from Payments.",
      color: AppColors.success,
    );
  }

  Future<void> _onPayNow(double totalPayable) async {
    if (_isPayLaterLoading || _isPayNowLoading) return;
    setState(() {
      _isPayNowLoading = true;
      _errorMessage = null;
    });

    try {
      // 1. Invalidate active bidding list & bids
      ref.invalidate(paginatedBidsProvider(widget.bid.job.id));
      ref.invalidate(serviceDetailProvider(widget.bid.job.id));
      ref.invalidate(activeBiddingProvider);
      ref.invalidate(paginatedRequestedServicesProvider('bidding'));

      // 2. Request Stripe checkout URL with cashback applied
      final checkoutResponse = await ref.read(checkoutRepoProvider).fetchUrl(
            widget.bid.job.id,
            applyCashback: _applyCashback,
            cashbackAmount: _applyCashback ? _chosenCashback : null,
            useMaxCashback: !_isCustomAmountMode,
          );

      if (!mounted) return;

      checkoutResponse.fold(
        (failure) {
          _showError(failure.message);
        },
        (data) async {
          setState(() => _isPayNowLoading = false);
          context.pop(true); // Close bottomsheet

          final isPaymentSuccess = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (context) => AddCardWebView(url: data.data.url),
            ),
          );

          if (isPaymentSuccess == true) {
            _showSnackBar(
              'Payment successfully completed!',
              color: AppColors.success,
            );
          }
        },
      );
    } on DioException catch (e) {
      final msg = _extractDioErrorMessage(e, "Payment failed.");
      _showError(msg);
    } catch (e) {
      _showError("Error: $e");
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

    // 1. Show floating SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );

    // 2. Show alert dialog so user definitely sees it even with bottomsheet open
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
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Helper for keyboard input type with decimal
class TextInputKeyTypeWithDecimal extends TextInputType {
  const TextInputKeyTypeWithDecimal()
      : super.numberWithOptions(decimal: true, signed: false);
}
