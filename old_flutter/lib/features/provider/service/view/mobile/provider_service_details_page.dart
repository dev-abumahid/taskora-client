import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/time_ago.dart';
import 'package:service_marketplace_au_frontend/core/helpers/datetime_formatters.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/viewmodel/feed_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';

class ProviderServiceDetailsPage extends ConsumerWidget {
  final String serviceId;
  const ProviderServiceDetailsPage({super.key, required this.serviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceDetailAsync = ref.watch(feedJobDetailProvider(serviceId));

    return Scaffold(
      appBar: const SecondaryAppBar(title: "Details"),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: serviceDetailAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Error: ${err.toString()}')),
          data: (response) {
            final serviceDetails = response?.data;
            if (serviceDetails == null) {
              return const Center(child: Text('Service details not found.'));
            }

            final categoryName = serviceDetails.category?.name ?? "N/A";
            final formattedStatus = _formatStatus(serviceDetails.status);

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenHPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppDimens.md),

                  // Dynamic Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      border: Border.all(color: const Color(0xFFBBF7D0)),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      formattedStatus,
                      style: const TextStyle(
                        color: Color(0xFF166534),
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
                        serviceDetails.title.isNotEmpty
                            ? serviceDetails.title
                            : "N/A",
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
                        serviceDetails.createdAt.timeAgo,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.md),

                  // Info Row with Overflow Prevention
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          serviceDetails.locationText.isNotEmpty
                              ? serviceDetails.locationText
                              : "N/A",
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
                        DatetimeFormatters.calculateDuration(
                          serviceDetails.startDate,
                          serviceDetails.endDate,
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      _buildVerticalDivider(),
                      Flexible(
                        child: Text(
                          categoryName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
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
                    serviceDetails.description.isNotEmpty
                        ? serviceDetails.description
                        : "N/A",
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppDimens.lg),

                  // Photos Section
                  if (serviceDetails.photos.isNotEmpty) ...[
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
                      imageUrls: serviceDetails.photos
                          .map((item) => item.fileUrl)
                          .toList(),
                    ),
                    const SizedBox(height: AppDimens.lg),
                  ],

                  // Price and Posted By Row (Fixed fallbacks)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            serviceDetails.myBid != null
                                ? '\$${serviceDetails.myBid!.price}'
                                : '\$${serviceDetails.budgetPrice}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            'Budget / Bid Price',
                            style: TextStyle(
                              fontSize: 13,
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
                            serviceDetails.postedBy.isNotEmpty
                                ? serviceDetails.postedBy
                                : "N/A",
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
            );
          },
        ),
      ),
    );
  }

  String _formatStatus(String status) {
    if (status.isEmpty) return "Unknown";
    return status
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isNotEmpty
              ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
              : '',
        )
        .join(' ');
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
