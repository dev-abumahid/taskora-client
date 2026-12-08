import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../app/theme/app_dimens.dart';
import '../../../../../../shared/widgets/profile_pic.dart';
import '../../../../../../shared/widgets/star_rating.dart';
import '../../../model/get_bids_list/get_bids_list_response_data.dart';

class BidSummary extends StatelessWidget {
  const BidSummary({super.key, required this.bid});

  final BidsItem bid;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: ProfilePic(
            imageUrl: bid.provider.avatarUrl ?? "",
            width: 100,
            height: 100,
            imageCircular: true,
            placeholder: bid.provider.name.split(' ').take(1).join(' '),
          ),
        ),

        SizedBox(height: 20),

        Center(
          child: Text(
            bid.provider.name,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              fontSize: AppDimens.fontLg,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        SizedBox(height: 5),

        Row(
          spacing: AppDimens.sm,
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            const Icon(Icons.email_outlined),
            Text(
              bid.provider.email ?? '',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                fontStyle: FontStyle.normal,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: 5),

        // Row(
        //   spacing: AppDimens.sm,
        //   mainAxisAlignment: MainAxisAlignment.center,
        //   children: [
        //     const Icon(Icons.call_outlined),
        //     Text(
        //       bid.provider.phone ?? '',
        //       style: GoogleFonts.inter(
        //         fontWeight: FontWeight.w400,
        //         fontSize: 14,
        //         fontStyle: FontStyle.normal,
        //         color: AppColors.textSecondary,
        //       ),
        //     ),
        //   ],
        // ),
        // SizedBox(height: 5),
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
                bid.provider.avgRating.toStringAsFixed(1),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            StarRating(rating: bid.provider.avgRating, maxStars: 5),
          ],
        ),

        SizedBox(height: 20),

        Text(
          bid.job.title,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: AppDimens.fontLg,
            color: AppColors.primary,
          ),
        ),
        _taskInfoRow(title: "Location:", value: bid.job.location),

        SizedBox(height: 5),

        _taskInfoRow(title: "Duration:", value: bid.job.serviceDuration),
        SizedBox(height: 5),

        _taskInfoRow(title: "Category:", value: bid.job.category),
        SizedBox(height: 5),

        _taskInfoRow(
          title: "Offer:",
          value: currencyFormat(bid.currency, bid.offerPrice),
        ),
      ],
    );
  }

  Widget _taskInfoRow({required String title, required String value}) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            title,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w400,
              fontSize: AppDimens.fontMd,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w500,
              fontSize: AppDimens.fontLg,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
