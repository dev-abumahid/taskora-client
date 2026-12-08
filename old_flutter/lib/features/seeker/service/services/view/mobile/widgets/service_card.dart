import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';

import '../../../../../../../app/theme/app_colors.dart';
import '../../../../../../../core/extensions/time_ago.dart';
import '../../../../../../../shared/widgets/star_rating.dart';
import '../../../../../posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';
import 'status_chip.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.service, this.onTap});

  final ServiceItem service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [AppColors.cardShadow],
      ),
      padding: EdgeInsets.all(10),
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusChip(
              text:
                  '${service.status[0].toUpperCase()}${service.status.substring(1)}',
              color: AppColors.status[service.status]!,
            ),

            SizedBox(height: 8),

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

                      SizedBox(width: 10),
                      Text(
                        service.createdAt.timeAgo,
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

            SizedBox(height: 8),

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
                        width: 18,
                        height: 18,
                        colorFilter: ColorFilter.mode(
                          AppColors.textSecondary,
                          BlendMode.srcIn,
                        ),
                      ),
                      SizedBox(width: 2),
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
                  height: 40,
                  width: 1,
                  color: AppColors.textSecondary,
                  margin: EdgeInsets.symmetric(horizontal: 5),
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
                      fontWeight: FontWeight.w400,
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.normal,
                    ),
                  ),
                ),

                Container(
                  height: 40,
                  width: 1,
                  color: AppColors.textSecondary,
                  margin: EdgeInsets.symmetric(horizontal: 5),
                ),

                Flexible(
                  child: Text(
                    service.category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.primary,
                      fontStyle: FontStyle.normal,
                    ),
                  ),
                ),
              ],
            ),

            if (service.selectedProviderInfo != null) _buildProviderInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderInfo() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(color: AppColors.divider, height: 20),

        Row(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipOval(
              child: Image.network(
                service.selectedProviderInfo?.avatarUrl ?? '',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return const Center(child: CircularProgressIndicator());
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.error, size: 50);
                },
              ),
            ),

            SizedBox(width: 10),

            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Expanded(
                        child: Text(
                          service.selectedProviderInfo?.businessName ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                            color: AppColors.textPrimary,
                            fontStyle: FontStyle.normal,
                          ),
                        ),
                      ),

                      StarRating(
                        rating: service.selectedProviderInfo?.avgRating ?? 0,
                      ),
                    ],
                  ),

                  Text(
                    service.selectedProviderInfo?.categoryNames.first ?? '',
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
      ],
    );
  }
}
