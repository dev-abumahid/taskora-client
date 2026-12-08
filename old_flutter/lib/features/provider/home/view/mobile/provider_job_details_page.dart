import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/time_ago.dart';
import 'package:service_marketplace_au_frontend/core/extensions/title_case.dart';
import 'package:service_marketplace_au_frontend/core/helpers/datetime_formatters.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/feed_detail/feed_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/submit_bid/submit_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/submit_bid/update_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/viewmodel/feed_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_text_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/details_photos_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class ProviderJobDetailsPage extends ConsumerWidget {
  final String jobId;
  const ProviderJobDetailsPage({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobDetailAsync = ref.watch(feedJobDetailProvider(jobId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: SecondaryAppBar(title: "Service Details"),
      body: SafeArea(
        child: jobDetailAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Error: ${err.toString()}')),
          data: (response) {
            final jobDetails = response?.data;
            // Check if the job is actively accepting bids/updates
            final status = jobDetails?.status.toLowerCase() ?? '';
            final bool isJobOpenForBidding =
                status == 'bidding' || status == 'posted';
            final bool hasExistingBid = jobDetails?.myBid != null;

            // Allow action if the job is active OR if the provider already has a bid to modify
            final bool canBidOrUpdate = isJobOpenForBidding || hasExistingBid;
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
                            color: const Color(0xFFFFF9C4), // Light yellow
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            jobDetails?.categoryName ?? "N/A",
                            style: const TextStyle(
                              color: Color(0xFF827717), // Darker yellow/olive
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppDimens.md),

                        // Title and "5 days ago"
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              jobDetails?.title ?? "N/A",
                              softWrap:
                                  true, // Allows title to wrap onto multiple lines
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(
                              height: 4,
                            ), // Spacing between title and time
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

                        // Location and Duration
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
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              height: 14,
                              width: 1,
                              color: Colors.grey.shade300,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              jobDetails
                                      ?.serviceDuration
                                      ?.toTitleCaseFromSnake ??
                                  'N/A',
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
                        if (jobDetails?.photos.isNotEmpty ?? false) ...[
                          const SizedBox(height: AppDimens.lg),
                          const Divider(height: 1, color: Color(0xFFF0F0F0)),
                          const SizedBox(height: AppDimens.lg),
                          // Photos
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
                            imageUrls:
                                jobDetails?.photos
                                    .map((photo) => photo.fileUrl)
                                    .toList() ??
                                [],
                          ),
                        ],
                        const SizedBox(height: AppDimens.lg),
                        const Divider(),
                        const SizedBox(height: AppDimens.lg),

                        // Budget and Posted By
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currencyFormat(
                                    jobDetails?.currency ?? "AUD",
                                    jobDetails?.budgetPrice ?? 0,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  'Budget',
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

                // Bottom Button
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
}

void showBidSubmitDialog({
  required String jobId,
  required MyBid? myBid,
  required BuildContext context,
}) {
  showGeneralDialog(
    context: context,
    pageBuilder: (context, anim1, anim2) {
      return Center(
        child: BidSubmitDialog(myBid: myBid, jobId: jobId),
      );
    },
  );
}

class BidSubmitDialog extends ConsumerStatefulWidget {
  final MyBid? myBid;
  final String jobId;

  const BidSubmitDialog({super.key, this.myBid, required this.jobId});

  @override
  ConsumerState<BidSubmitDialog> createState() => _BidSubmitDialogState();
}

class _BidSubmitDialogState extends ConsumerState<BidSubmitDialog> {
  final _bidAmountController = TextEditingController();
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.myBid != null) {
      _bidAmountController.text = widget.myBid!.price.toString();
    }
  }

  @override
  void dispose() {
    _bidAmountController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitBid(MyBid? myBid) async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);

    final rawAmount = _bidAmountController.text.trim();
    final priceInCents = double.tryParse(rawAmount) ?? 0;
    final message = _messageController.text.trim();

    final isUpdating = myBid != null;
    final bool success;

    if (isUpdating) {
      success = await ref
          .read(updateBidViewModelProvider.notifier)
          .updateBid(
            request: UpdateBidRequest(
              bidId: myBid.id,
              price: priceInCents,
              message: message,
            ),
          );
    } else {
      success = await ref
          .read(submitBidViewModelProvider.notifier)
          .submitBid(
            request: SubmitBidRequest(
              jobId: widget.jobId,
              price: priceInCents,
              message: message,
            ),
          );
    }

    if (!mounted) return;

    if (success) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            isUpdating
                ? 'Bid updated successfully!'
                : 'Bid submitted successfully!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      final errState = isUpdating
          ? ref.read(updateBidViewModelProvider)
          : ref.read(submitBidViewModelProvider);

      String errMsg =
          'Failed to ${isUpdating ? 'update' : 'submit'} bid. Please try again.';

      if (errState.error is DioException) {
        final dioErr = errState.error as DioException;
        final responseData = dioErr.response?.data;

        if (responseData is Map<String, dynamic> &&
            responseData['message'] != null) {
          errMsg = responseData['message'].toString();
        } else if (dioErr.type == DioExceptionType.connectionTimeout ||
            dioErr.type == DioExceptionType.receiveTimeout) {
          errMsg = 'Connection timed out. Please check your network.';
        } else if (dioErr.type == DioExceptionType.connectionError) {
          errMsg = 'No internet connection.';
        } else if (dioErr.message != null && dioErr.message!.isNotEmpty) {
          errMsg = dioErr.message!;
        }
      } else if (errState.error != null) {
        final raw = errState.error.toString();
        errMsg = raw.startsWith('Exception: ') ? raw.substring(11) : raw;
      }

      messenger.showSnackBar(
        SnackBar(content: Text(errMsg), backgroundColor: AppColors.error),
      );
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final submitBidState = ref.watch(submitBidViewModelProvider);
    final updateBidState = ref.watch(updateBidViewModelProvider);
    final isSubmitting = submitBidState.isLoading || updateBidState.isLoading;

    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppDimens.lg),
        padding: const EdgeInsets.all(AppDimens.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.myBid != null ? 'Update Bid' : 'Make a Bid',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.lg),
              CustomTextField(
                controller: _bidAmountController,
                label: "Your Bid Amount",
                hint: "e.g. ${currencyFormat("AUD", 120)}",
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                validator: Validators.budget,
              ),
              const SizedBox(height: AppDimens.lg),
              CustomTextField(
                controller: _messageController,
                label: "Message to Client",
                hint: "Write a message...",
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a message.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppDimens.xl),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  isLoading: isSubmitting,
                  label: widget.myBid != null ? 'Update Bid' : 'Submit Bid',
                  onPressed: () => _submitBid(widget.myBid),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
