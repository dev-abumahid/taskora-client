import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/web/dialog/review_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/service_info.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/star_rating.dart';

class ServiceDetail extends StatelessWidget {
  final ServiceItem serviceData;
  final bool isComingFromBidding;
  final VoidCallback? onRefresh;

  const ServiceDetail({
    super.key,
    required this.serviceData,
    this.onRefresh,
    this.isComingFromBidding = false,
  });

  bool get _isBiddingStatus => serviceData.status.toLowerCase() == 'bidding';

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        if (isComingFromBidding) {
          context.push(
            RouteNames.seekerBiddingDetails.replaceFirst(':id', serviceData.id),
          );
        } else {
          context.push(
            RouteNames.seekerServiceDetails.replaceFirst(':id', serviceData.id),
          );
        }

        if (context.mounted) onRefresh?.call();
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          boxShadow: [
            BoxShadow(
              color: const Color(0x407E7E7E),
              offset: const Offset(0, 0),
              blurRadius: AppDimens.sm,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimens.lg,
          children: [
            ServiceListItemInfo(
              status: serviceData.status,
              title: serviceData.title,
              createdAt: serviceData.createdAt,
              locationText: serviceData.locationText,
              budgetPrice: serviceData.totalBudget,
              categoryName: serviceData.category.name,
              description: serviceData.description,
              currency: serviceData.currency ?? "AUD",
            ),

            // ── Conditional Render Phase: Selected Assigned Provider Profile Row ──
            if (serviceData.selectedProviderInfo != null) ...[
              const Divider(),
              _ProviderSection(
                providerInfo: serviceData.selectedProviderInfo!,
                serviceData: serviceData,
                status: serviceData.status,
                onRefresh: onRefresh,
              ),
            ],

            // ── Conditional Render Phase: Active Bidding Metadata Controls ──
            if (_isBiddingStatus) ...[
              const Divider(),
              _BiddingMetricsSection(serviceData: serviceData),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProviderSection extends StatelessWidget {
  final SelectedProviderInfo providerInfo;
  final ServiceItem serviceData;
  final String status;
  final VoidCallback? onRefresh;

  const _ProviderSection({
    required this.providerInfo,
    required this.serviceData,
    required this.status,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isCompact = LayoutUtils.isMobileOrTablet(context);

    return Flex(
      direction: isCompact ? Axis.vertical : Axis.horizontal,
      crossAxisAlignment: isCompact
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      spacing: AppDimens.md,
      children: [
        Row(
          spacing: 18,
          children: [
            ProfilePic(
              imageUrl: providerInfo.avatarUrl ?? "",
              placeholder: providerInfo.businessName ?? "N/A",
              width: 40,
              height: 40,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: AppDimens.sm,
                  children: [
                    Text(
                      providerInfo.businessName ?? "N/A",
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: AppDimens.fontMd,
                        color: Color(0xFF0E0E0E),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    StarRating(rating: providerInfo.avgRating, maxStars: 5),
                  ],
                ),
                Text(
                  providerInfo.categoryNames.isNotEmpty == true
                      ? providerInfo.categoryNames.first
                      : '',
                  style: const TextStyle(
                    fontSize: AppDimens.fontSm,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (!isCompact) const Spacer(),
        if (status == "completed" && !serviceData.hasReviewed)
          PrimaryButton(
            isOutlined: true,
            label: "Leave a Review",
            width: isCompact ? double.infinity : 180,
            height: 44,
            textColor: AppColors.textPrimary,
            borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
            onPressed: () {
              showLeaveAReviewDialog(
                context,
                jobID: serviceData.id,
                providerName: providerInfo.businessName ?? "N/A",
                serviceName: serviceData.title,
              );
              onRefresh?.call();
            },
          ),
      ],
    );
  }
}

class _BiddingMetricsSection extends StatelessWidget {
  final ServiceItem serviceData;
  const _BiddingMetricsSection({required this.serviceData});

  @override
  Widget build(BuildContext context) {
    final isCompact = LayoutUtils.isMobileOrTablet(context);

    return Flex(
      direction: isCompact ? Axis.vertical : Axis.horizontal,
      crossAxisAlignment: isCompact
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      spacing: AppDimens.md,
      children: [
        Wrap(
          spacing: AppDimens.md,
          runSpacing: AppDimens.sm,
          alignment: WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              "${serviceData.bidCount} Bids",
              style: const TextStyle(
                fontSize: AppDimens.fontXl2,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: AppDimens.fontLg,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
                children: [
                  const TextSpan(text: "Top Bid: "),
                  TextSpan(
                    text: "\$${serviceData.topBidPrice ?? 0}",
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (!isCompact) const Spacer(),
        PrimaryButton(
          onPressed: () {
            context.push(
              RouteNames.taskBidding.replaceFirst(':taskId', serviceData.id),
              extra: serviceData.id,
            );
          },
          label: "View Bids",
          width: isCompact ? null : 180,
          height: 44,
          color: Colors.white,
          textColor: AppColors.textPrimary,
          isOutlined: true,
          borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ],
    );
  }
}
