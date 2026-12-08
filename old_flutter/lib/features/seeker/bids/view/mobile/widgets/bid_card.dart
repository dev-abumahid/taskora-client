import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../app/theme/app_dimens.dart';
import '../../../../../../shared/widgets/primary_button.dart';
import '../../../../../../shared/widgets/profile_pic.dart';
import '../../../../../../shared/widgets/star_rating.dart';
import '../../../model/get_bids_list/get_bids_list_response_data.dart';
import '../../../model/post_select_bid/post_select_bid_request.dart';
import '../../../viewmodel/accept_offer_viewmodel.dart';
import '../../../viewmodel/bids_list_viewmodel.dart';

class BidCard extends ConsumerStatefulWidget {
  const BidCard({
    super.key,
    required this.item,
    this.onTap,
    required this.onAccept,
  });

  final BidsItem item;
  final VoidCallback? onTap;
  final VoidCallback onAccept;

  @override
  ConsumerState<BidCard> createState() => _BidCardState();
}

class _BidCardState extends ConsumerState<BidCard> {
  bool _isSelecting = false;

  Future<void> _handleAccept() async {
    if (_isSelecting) return;
    setState(() => _isSelecting = true);

    try {
      final response = await ref.read(bidsListViewModelProvider.notifier).selectBid(
        request: PostSelectBidRequest(
          jobID: widget.item.job.id,
          bidID: widget.item.id,
        ),
      );

      if (response.success != true) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response.message.isNotEmpty
                    ? response.message
                    : "Failed to select bidder.",
              ),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
        return;
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      String msg = "Failed to select bidder.";
      if (data is Map && data['message'] != null) {
        msg = data['message'].toString();
      } else if (e.message != null && e.message!.isNotEmpty) {
        msg = e.message!;
      }

      if (!msg.toLowerCase().contains('already been selected')) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
        return;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      return;
    } finally {
      if (mounted) {
        setState(() => _isSelecting = false);
      }
    }

    if (!context.mounted) return;
    widget.onAccept();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [AppColors.cardShadow],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: widget.onTap,
            child: Row(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfilePic(
                  imageUrl: item.provider.avatarUrl ?? "",
                  placeholder: item.provider.name.isEmpty
                      ? (item.provider.email ?? 'U')
                      : item.provider.name,
                  width: 50,
                  height: 50,
                  imageCircular: true,
                ),

                SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      Row(
                        spacing: AppDimens.sm,
                        children: [
                          Expanded(
                            child: Text(
                              item.provider.name,
                              style: GoogleFonts.inter(
                                fontSize: AppDimens.fontLg,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (item.unreadMessageCount > 0)
                            Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  item.unreadMessageCount.toString(),
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: AppDimens.fontXs,
                                  ),
                                ),
                              ),
                            ),

                          Icon(Icons.more_vert_outlined),
                        ],
                      ),

                      Row(
                        spacing: AppDimens.md,
                        children: [
                          const Icon(Icons.email_outlined),
                          Expanded(
                            child: Text(
                              item.provider.email ?? 'N/A',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),

                      // Row(
                      //   spacing: AppDimens.md,
                      //   children: [
                      //     const Icon(Icons.call_outlined),
                      //     Text(item.provider.phone ?? 'N/A'),
                      //   ],
                      // ),
                      _buildRattingSection(item),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                flex: 4,
                child: PrimaryButton(
                  label: "Accept Offer",
                  height: 60,
                  isLoading: _isSelecting,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    topLeft: Radius.circular(8),
                  ),
                  onPressed: _handleAccept,
                ),
              ),

              Expanded(
                flex: 3,
                child: Container(
                  height: 60,
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimens.md,
                    vertical: AppDimens.sm,
                  ),
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(232, 232, 232, 1),
                    borderRadius: BorderRadius.only(
                      bottomRight: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currencyFormat(item.currency, item.offerPrice),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: AppDimens.fontXl,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        item.job.isLongTerm ? "Long Term" : "One Time",
                        style: GoogleFonts.inter(
                          fontSize: AppDimens.fontSm,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Row _buildRattingSection(BidsItem item) {
    return Row(
      spacing: AppDimens.md,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.sm,
            vertical: AppDimens.xxs,
          ),
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          ),
          child: Text(
            item.provider.avgRating.toStringAsFixed(1),
            style: GoogleFonts.inter(color: Colors.white),
          ),
        ),
        StarRating(rating: item.provider.avgRating, maxStars: 5),
      ],
    );
  }
}
