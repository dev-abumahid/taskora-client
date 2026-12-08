import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/time_ago.dart';
import 'package:service_marketplace_au_frontend/core/helpers/datetime_formatters.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/view/mobile/provider_job_details_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/viewmodel/feed_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class ProviderBidDetailsPage extends ConsumerWidget {
  final String jobId;

  const ProviderBidDetailsPage({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobDetailAsync = ref.watch(feedJobDetailProvider(jobId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SecondaryAppBar(title: "Bid Details"),
      body: SafeArea(
        child: jobDetailAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Error: ${err.toString()}')),
          data: (response) {
            final jobDetails = response?.data;
            final status = jobDetails?.status.toLowerCase() ?? '';

            // Status & bid condition checks
            final bool isJobInBidding =
                status == 'bidding' || status == 'posted';
            final bool hasExistingBid = jobDetails?.myBid != null;
            final bool canBidOrUpdate = isJobInBidding;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.screenHPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppDimens.sm),

                        // Category Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF9C3),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            jobDetails?.categoryName ?? "N/A",
                            style: const TextStyle(
                              color: Color(0xFF854D0E),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppDimens.md),

                        // Title and Timestamp
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              jobDetails?.title ?? "N/A",
                              softWrap: true,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              jobDetails?.createdAt.timeAgo ?? "N/A",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimens.md),

                        // Location, Budget, and Duration Info Row
                        Row(
                          children: [
                            const ReusableSvgImage(
                              assetPath:
                                  'assets/icons/location_outline_icon.svg',
                              width: 16,
                              height: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                jobDetails?.locationText ?? "N/A",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                            _buildVerticalDivider(),
                            Text(
                              currencyFormat(
                                jobDetails?.currency ?? "AUD",
                                jobDetails?.budgetPrice ?? 0,
                              ),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            _buildVerticalDivider(),
                            Text(
                              DatetimeFormatters.calculateDuration(
                                jobDetails?.startDate,
                                jobDetails?.endDate,
                              ),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimens.lg),
                        const Divider(height: 1, color: Color(0xFFF0F0F0)),
                        const SizedBox(height: AppDimens.lg),

                        // Task Description
                        const Text(
                          'Task Description',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppDimens.md),
                        Text(
                          jobDetails?.description ?? "N/A",
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade600,
                            height: 1.5,
                          ),
                        ),

                        // Photos
                        if (jobDetails?.photos.isNotEmpty ?? false) ...[
                          const SizedBox(height: AppDimens.lg),
                          const Divider(height: 1, color: AppColors.divider),
                          const SizedBox(height: AppDimens.lg),
                          const Text(
                            'Photos',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppDimens.md),
                          PhotoGallery(
                            imageUrls: (jobDetails?.photos ?? [])
                                .map((item) => item.fileUrl)
                                .toList(),
                          ),
                        ],
                        const SizedBox(height: AppDimens.lg),
                        const Divider(height: 1, color: AppColors.divider),
                        const SizedBox(height: AppDimens.lg),

                        // Bid Amount and Posted By
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currencyFormat(
                                    jobDetails?.currency ?? "AUD",
                                    jobDetails?.myBid?.price.toDouble() ?? 0,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  'Your Bid Amount',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Posted by',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                Text(
                                  jobDetails?.postedBy ?? "N/A",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimens.xl),
                      ],
                    ),
                  ),
                ),

                // Dynamic Submit / Update Bid Button
                if (canBidOrUpdate)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.screenHPadding,
                      AppDimens.sm,
                      AppDimens.screenHPadding,
                      AppDimens.screenVPadding,
                    ),
                    child: PrimaryButton(
                      label: hasExistingBid ? 'Update Bid' : 'Submit Bid',
                      onPressed: () {
                        showBidSubmitDialog(
                          context: context,
                          jobId: jobId,
                          myBid: jobDetails?.myBid,
                        );
                      },
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      height: 14,
      width: 1,
      color: Colors.grey.shade300,
    );
  }
}
