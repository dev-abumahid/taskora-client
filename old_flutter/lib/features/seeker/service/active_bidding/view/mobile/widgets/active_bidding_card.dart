import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';

import '../../../../../../../app/theme/app_colors.dart';
import '../../../../../posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';
import '../../../../services/view/mobile/widgets/status_chip.dart';

class ActiveBiddingCard extends StatelessWidget {
  const ActiveBiddingCard({super.key, required this.service, this.onTap});

  final ServiceItem service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [AppColors.cardShadow],
      ),
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: .max,
              mainAxisAlignment: .spaceBetween,
              children: [
                StatusChip(
                  text: service.status,
                  color: AppColors.status[service.status]!,
                ),

                const Icon(Icons.more_vert_outlined, color: AppColors.textSecondary),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          service.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                            fontStyle: FontStyle.normal,
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),
                      Text(
                        _formatTimeAgo(
                          DateTime.tryParse(service.createdAt.toString()) ??
                              DateTime.now(),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w400,
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        "assets/icons/location_outline_icon.svg",
                        width: 15,
                        height: 15,
                        colorFilter: const ColorFilter.mode(
                          AppColors.textSecondary,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          service.locationText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w400,
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontStyle: FontStyle.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  height: 16,
                  width: 1,
                  color: AppColors.cardBorder,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),

                Flexible(
                  child: Text(
                    currencyFormat(
                      service.currency ?? "AUD",
                      service.totalBudget,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.normal,
                    ),
                  ),
                ),

                Container(
                  height: 16,
                  width: 1,
                  color: AppColors.cardBorder,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),

                Flexible(
                  child: Text(
                    service.category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppColors.primary,
                      fontStyle: FontStyle.normal,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '${service.bidCount} Bids Received',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.primary,
                    fontStyle: FontStyle.normal,
                  ),
                ),

                const Spacer(),

                Text(
                  'Top Bid: ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w400,
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.normal,
                  ),
                ),
                Text(
                  '\$${service.topBidPrice}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontStyle: FontStyle.normal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);

    if (diff.inDays > 0) return '${diff.inDays} days ago';

    if (diff.inHours > 0) return '${diff.inHours} hours ago';

    if (diff.inMinutes > 0) return '${diff.inMinutes} minutes ago';

    return 'Just now';
  }
}
