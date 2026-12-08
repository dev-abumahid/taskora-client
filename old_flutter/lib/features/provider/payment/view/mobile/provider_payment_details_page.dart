import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/helpers/datetime_formatters.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/viewmodel/feed_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/details_photos_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';

class ProviderPaymentDetailsPage extends ConsumerWidget {
  final String jobId;
  final String status; // "Pending", "Paid", "Refunded"

  const ProviderPaymentDetailsPage({
    super.key,
    required this.jobId,
    required this.status,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentServiceDetailsSync = ref.watch(feedJobDetailProvider(jobId));

    return Scaffold(
      appBar: SecondaryAppBar(title: "$status Payment Details"),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: paymentServiceDetailsSync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Error: ${err.toString()}')),
          data: (response) {
            final serviceDetails = response?.data;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenHPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppDimens.lg),

                  // Title and Time Ago
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          serviceDetails?.title ?? "N/A",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimens.sm),
                      Text(
                        DatetimeFormatters.getTimeAgo(
                          serviceDetails?.createdAt,
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.sm),

                  // Info Row: Location | Duration | Category
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        serviceDetails?.locationText ?? "N/A",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      _buildVerticalDivider(),
                      Text(
                        DatetimeFormatters.calculateDuration(
                          serviceDetails?.startDate,
                          serviceDetails?.endDate,
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      _buildVerticalDivider(),
                      Text(
                        serviceDetails?.categoryName ?? "N/A",
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.lg),
                  const Divider(color: AppColors.divider),
                  const SizedBox(height: AppDimens.lg),

                  // Task Description
                  const Text(
                    'Task Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.md),
                  Text(
                    serviceDetails?.description ?? "N/A",
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                  ),
                  if (serviceDetails?.photos.isNotEmpty ?? false) ...[
                    const SizedBox(height: AppDimens.lg),
                    const Divider(color: AppColors.divider),
                    const SizedBox(height: AppDimens.lg),
                    // Photos
                    const Text(
                      'Photos',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.md),
                    PhotoGallery(
                      imageUrls: (serviceDetails?.photos ?? []).isNotEmpty
                          ? serviceDetails!.photos
                                .map((item) => item.fileUrl)
                                .toList()
                          : [],
                    ),
                  ],
                  const SizedBox(height: AppDimens.xl),

                  // Price and Posted By Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currencyFormat(
                              serviceDetails?.currency ?? "AUD",
                              serviceDetails?.myBid?.price.toDouble() ?? 0,
                            ),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            status == "Pending" ? "Due" : "Refunded",
                            style: TextStyle(
                              fontSize: 14,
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
                              fontSize: 13,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          Text(
                            serviceDetails?.postedBy ?? "N/A",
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
                  const SizedBox(height: AppDimens.xl2),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      height: 16,
      width: 1,
      color: Colors.grey.shade300,
    );
  }
}
