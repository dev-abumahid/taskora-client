import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/view/mobile/widgets/contract_download.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/view/web/dialog/contract_paper.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_requested_services/get_requested_services_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/viewmodel/requested_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service/services/view_model/services_view_model.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/delete_job/delete_job_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_service_detail/get_service_detail_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/put_update_service_detail/put_update_service_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/web/dialog/cancel_requested_service.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/web/dialog/cancel_subscription.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/web/dialog/edit_service.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/web/dialog/request_refund.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/web/dialog/review_provider.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_stepper.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/star_rating.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/status_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/task_brief_info.dart';

class ServiceDetailsPage extends ConsumerStatefulWidget {
  final String? jobId;
  final bool isComingFromBidding;
  const ServiceDetailsPage({
    super.key,
    this.jobId,
    this.isComingFromBidding = false,
  });

  @override
  ConsumerState<ServiceDetailsPage> createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends ConsumerState<ServiceDetailsPage> {
  int currentStep = 1;

  int _mapStatusToStep(String status) {
    switch (status.toLowerCase()) {
      case 'posted':
        return 1;
      case 'bidding':
        return 1;
      case 'selected':
        return 2;
      case 'in_progress':
        return 3;
      case 'completed':
        return 5;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveJobId =
        widget.jobId ?? (GoRouterState.of(context).extra as String? ?? "");
    final serviceDetailAsync = ref.watch(serviceDetailProvider(effectiveJobId));

    return Padding(
      padding: const EdgeInsets.all(AppDimens.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageBar(
            title: "Service Details",
            onBack: () {
              // if (widget.isComingFromBidding) {
              //   context.go(RouteNames.bidding);
              // } else {
              //   context.go(RouteNames.seekerServices);
              // }
              ref
                  .read(
                    paginatedRequestedServicesProvider('requested').notifier,
                  )
                  .refresh();
              context.pop();
            },
          ),
          const SizedBox(height: AppDimens.md),
          Expanded(
            child: serviceDetailAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text("Error: $err")),
              data: (response) {
                if (response == null) {
                  return const Center(child: Text("Service not found"));
                }
                final data = response.data;
                currentStep = _mapStatusToStep(data.status);
                return buildContent(data, effectiveJobId);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildContent(GetServiceDetailResponseData data, String jobId) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.lg,
      ),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: CustomStepper(steps: data.statusRail),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: DetailSection(
                currentStep: currentStep,
                data: data,
                jobId: jobId,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool> showDeleteJobConfirmationDialog(
  BuildContext context,
  WidgetRef ref,
  String jobId,
) async {
  final confirmDelete = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Delete Job'),
        content: const Text(
          'Are you sure you want to delete this job? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'No',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes', style: TextStyle(color: AppColors.error)),
          ),
        ],
      );
    },
  );

  // Return early if user cancelled
  if (confirmDelete != true || !context.mounted) {
    return false;
  }

  // Capture contexts/messengers safely before async gaps
  final scaffoldMessenger = ScaffoldMessenger.of(context);
  BuildContext? dialogContextRef;

  // Show Loading Spinner
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      dialogContextRef = dialogContext;
      return const Center(child: CircularProgressIndicator());
    },
  );

  try {
    final request = DeleteJobRequest(jobID: jobId);
    final response = await ref
        .read(serviceDetailViewModelProvider.notifier)
        .deleteJob(serviceId: jobId, request: request);

    // Always dismiss loading dialog before handling success/failure
    if (dialogContextRef != null && dialogContextRef!.mounted) {
      Navigator.pop(dialogContextRef!);
    }

    if (response.success) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Job deleted successfully')),
      );

      // Refresh list based on platform safely
      if (kIsWeb) {
        await ref
            .read(paginatedRequestedServicesProvider('requested').notifier)
            .refresh();
      } else {
        await ref
            .read(servicesProvider.notifier)
            .fetchMyRequests(GetRequestedServicesRequest());
      }

      return true;
    } else {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(response.message),
          backgroundColor: Colors.redAccent,
        ),
      );
      return false;
    }
  } on DioException catch (e) {
    // Ensure loading dialog is dismissed on Dio error
    if (dialogContextRef != null && dialogContextRef!.mounted) {
      Navigator.pop(dialogContextRef!);
    }

    final message = e.response?.data?['message'] ?? "Something went wrong";
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(message.toString()),
        backgroundColor: Colors.redAccent,
      ),
    );
    return false;
  } catch (e) {
    if (dialogContextRef != null && dialogContextRef!.mounted) {
      Navigator.pop(dialogContextRef!);
    }

    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text('An error occurred: $e'),
        backgroundColor: Colors.redAccent,
      ),
    );
    return false;
  }
}

class DetailSection extends ConsumerWidget {
  final int currentStep;
  final GetServiceDetailResponseData data;
  final String jobId;

  const DetailSection({
    super.key,
    required this.data,
    required this.jobId,
    this.currentStep = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isMobile = LayoutUtils.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppDimens.lg),
        if (currentStep == 5 && !isMobile) ...[
          buildSeekerWithReviewInfo(context, data, isMobile),
          const SizedBox(height: AppDimens.xl),
        ],
        if (currentStep <= 3 && !LayoutUtils.isMobile(context)) ...[
          _taskStatus(data.status),
          const SizedBox(height: AppDimens.mdLg),
        ],
        _taskInfo(
          context: context,
          ref: ref,
          data: data,
          showEdit:
              (data.status == "cancellation_awaiting" ||
                  data.status == "cancelled")
              ? false
              : (currentStep <= 1),
          showDeleteJobButton:
              ((data.status.toLowerCase() == 'posted' && !isMobile)),
        ),
        const SizedBox(height: AppDimens.lg),
        const Divider(thickness: 1, color: Color(0xFFD9D9D9)),
        const SizedBox(height: AppDimens.lg),
        if (currentStep == 5 && isMobile) ...[
          buildSeekerWithReviewInfo(context, data, isMobile),
          const SizedBox(height: AppDimens.lg),
          const Divider(thickness: 1, color: Color(0xFFD9D9D9)),
          const SizedBox(height: AppDimens.lg),
        ],
        _taskDescription(data.description),
        if (data.photos.isNotEmpty) ...[
          const SizedBox(height: AppDimens.lg),
          const Divider(thickness: 1, color: Color(0xFFD9D9D9)),
          const SizedBox(height: AppDimens.lg),
          _photoGallery(
            data.photos
                .map(
                  (p) => PutUpdateAJobPhoto(
                    fileUrl: p.fileUrl,
                    sortOrder: p.sortOrder,
                  ),
                )
                .toList(),
          ),
        ],
        const SizedBox(height: AppDimens.lg),
        const Divider(thickness: 1, color: Color(0xFFD9D9D9)),
        if (data.status != "cancellation_awaiting" &&
            data.status != "cancelled") ...[
          const SizedBox(height: AppDimens.lg),
          _serviceActions(context, currentStep, data, isMobile, ref),
        ],
      ],
    );
  }

  Widget _taskStatus(String status) {
    return Row(children: [buildStatus(status)]);
  }

  Widget _taskInfo({
    required BuildContext context,
    required WidgetRef ref,
    required GetServiceDetailResponseData data,
    required bool showEdit,
    required bool showDeleteJobButton,
  }) {
    String changeDurationText(String? duration) {
      if (duration == "single_task") {
        return "Single Task";
      } else if (duration == "1_month") {
        return "1 Month";
      } else if (duration == "3_month") {
        return "3 Months";
      } else if (duration == "6_month") {
        return "6 Months";
      } else {
        return duration?.replaceAll('_', ' ') ?? "N/A";
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.md,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Wrapped Text in Expanded to bound its width within the Row
            Expanded(
              child: Text(
                data.title,
                style: const TextStyle(
                  fontSize: AppDimens.fontXl2,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (showEdit) ...[
              if (LayoutUtils.isMobile(context)) const Spacer(),
              IconButton(
                iconSize: 24,
                onPressed: () {
                  if (!context.mounted) return;
                  if (data.status.toLowerCase() != 'bidding') {
                    showEditServiceDialog(
                      context,
                      jobId: data.id,
                      disableBudgetEdit: data.status != 'posted',
                    );
                  } else {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Edit not available at bidding stage"),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.edit),
              ),
            ],
            if (showDeleteJobButton) ...[
              if (!showEdit || !LayoutUtils.isMobile(context)) const Spacer(),
              _buildDeleteButton(context, ref),
            ],
          ],
        ),
        TaskBriefInfoRow(
          locationText: data.locationText,
          budgetPrice: data.totalBudget,
          categoryName: data.category['name'] ?? 'General',
          currency: data.currency,
        ),
        Row(
          children: [
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: Color(0xFF717272),
                ),
                children: [
                  const TextSpan(text: "Duration: "),
                  TextSpan(
                    text: changeDurationText(data.serviceDuration),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (data.startDate != null)
                    TextSpan(
                      text:
                          ", from ${DateFormat('MMM dd, yyyy').format(DateTime.parse(data.startDate!))}",
                    ),
                  if (data.scheduledDays != null &&
                      data.scheduledDays!.isNotEmpty)
                    TextSpan(text: " - ${data.scheduledDays!.join(', ')}"),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeleteButton(
    BuildContext context,
    WidgetRef ref, {
    double? width,
  }) {
    return InkWell(
      onTap: () async {
        final isDeleted = await showDeleteJobConfirmationDialog(
          context,
          ref,
          jobId,
        );

        if (isDeleted && context.mounted) {
          context.pop();
        }
      },
      borderRadius: BorderRadius.circular(AppDimens.sm),
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: AppDimens.sm,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimens.sm),
          color: const Color.fromRGBO(255, 235, 235, 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: width != null ? MainAxisSize.max : MainAxisSize.min,
          children: [
            const Icon(Icons.delete_outline, color: AppColors.error),
            const SizedBox(width: AppDimens.xs),
            const Text(
              "Delete Job",
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _taskDescription(String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.md,
      children: [
        const Text(
          "Task Description",
          softWrap: true,
          style: TextStyle(
            fontSize: AppDimens.fontLg,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          description,
          style: const TextStyle(
            fontSize: AppDimens.fontLg,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _photoGallery(List<PutUpdateAJobPhoto> photos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.md,
      children: [
        const Text(
          "Photos",
          softWrap: true,
          style: TextStyle(
            fontSize: AppDimens.fontLg,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        PhotoGallery(
          isEditMode: false,
          imageUrls: photos.map((p) => p.fileUrl).toList(),
        ),
      ],
    );
  }

  Future<bool?> _showContractDownloadDialog(
    BuildContext context, {
    required String serviceId,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => ContractPaperDialog(jobId: serviceId),
    );
  }

  Widget _serviceActions(
    BuildContext context,
    int currentStep,
    GetServiceDetailResponseData data,
    bool isMobile,
    WidgetRef ref,
  ) {
    final double? buttonWidth = isMobile ? double.infinity : 180;
    final double contractWidth = isMobile ? double.infinity : 200;

    // 1. Build common list of action widgets based on step and status logic
    final List<Widget> actions = [];

    if (currentStep <= 1) {
      actions.add(_bidAction(context, data.id, width: buttonWidth));
      if (isMobile && data.status.toLowerCase() == 'posted') {
        actions.add(_buildDeleteButton(context, ref, width: buttonWidth));
      }
    } else if (currentStep >= 2 && currentStep <= 5) {
      if (!data.shortTerm) {
        // Contract Download Action
        if (data.paymentStatus == 'subscription_ongoing' ||
            data.paymentStatus == 'succeeded') {
          actions.add(
            PrimaryButton(
              label: 'Download Contract',
              width: contractWidth,
              height: 44,
              onPressed: () {
                _showContractDownloadDialog(context, serviceId: data.id);
              },
            ),
          );
        }
        // Cancel Subscription Action (Active before completed)
        if ((currentStep == 3 || currentStep == 2) &&
            data.subscriptionActive &&
            data.paymentStatus != 'refunded') {
          actions.add(
            PrimaryButton(
              onPressed: () => showCancelSubscriptionDialog(context, data.id),
              label: "Cancel Subscription",
              width: contractWidth,
              height: 44,
              color: Colors.white,
              isOutlined: true,
              textColor: AppColors.textSecondary,
              borderSide: const BorderSide(
                color: AppColors.cardBorder,
                width: 1,
              ),
            ),
          );
        }
      } else if (currentStep < 5) {
        // Short Term Cancel Action (Active before completed)
        actions.add(
          _requestedServiceAction(context, data.id, width: buttonWidth),
        );
      }

      // Refund Action (Completed step)
      if (currentStep == 5) {
        actions.add(
          _refundAction(
            context,
            data.id,
            data.serviceDuration,
            isMobile: isMobile,
            isLongTerm: !data.shortTerm,
          ),
        );
      }
    }

    // 2. Mobile Layout (Vertical Column)
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimens.md,
        children: [
          BudgetStatusColumn(
            currency: data.currency,
            topBidPrice: data.budgetPrice,
            offerPrice: data.acceptedOfferPrice,
            status: data.status,
          ),
          if (actions.isNotEmpty) const SizedBox(height: AppDimens.xs),
          ...actions,
        ],
      );
    }

    // 3. Desktop Layout (Horizontal Row)
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        BudgetStatusColumn(
          currency: data.currency,
          topBidPrice: data.budgetPrice,
          offerPrice: data.acceptedOfferPrice,
          status: data.status,
        ),
        const Spacer(),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppDimens.md,
          children: actions,
        ),
      ],
    );
  }

  Widget _bidAction(BuildContext context, String jobId, {double? width}) {
    return PrimaryButton(
      onPressed: () {
        context.push(
          RouteNames.taskBidding.replaceFirst(':taskId', jobId),
          extra: jobId,
        );
      },
      label: "View Bids",
      width: width,
      height: 44,
    );
  }

  Widget _requestedServiceAction(
    BuildContext context,
    String jobId, {
    double? width,
  }) {
    return PrimaryButton(
      onPressed: () async {
        final result = await showCancelRequestedServiceDialog(context, jobId);
        if (result == true) {
          if (!context.mounted) return;
          context.pop();
        }
      },
      label: "Cancel Request",
      width: width,
      height: 44,
    );
  }

  Widget _refundAction(
    BuildContext context,
    String jobID,
    String? serviceDuration, {
    required bool isMobile,
    required bool isLongTerm,
  }) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimens.md,
        children: [
          PrimaryButton(
            onPressed: () => showRequestRefundDialog(context, jobId: jobID),
            label: "Request Refund",
            width: double.infinity,
            height: 44,
          ),
        ],
      );
    }

    return Row(
      spacing: AppDimens.mdLg,
      children: [
        PrimaryButton(
          onPressed: () => showRequestRefundDialog(context, jobId: jobID),
          label: "Request Refund",
          width: 180,
          height: 44,
        ),
      ],
    );
  }

  Widget buildSeekerWithReviewInfo(
    BuildContext context,
    GetServiceDetailResponseData data,
    bool isMobile,
  ) {
    final provider = data.selectedProviderInfo;
    if (provider == null) return const SizedBox.shrink();

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimens.md,
        children: [
          Row(
            spacing: AppDimens.md,
            children: [
              ProfilePic(
                imageUrl: provider.avatarUrl ?? "",
                placeholder: provider.businessName ?? "N/A",
                width: 48,
                height: 48,
                imageCircular: true,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppDimens.xs,
                  children: [
                    Text(
                      provider.businessName ?? "N/A",
                      style: const TextStyle(
                        fontSize: AppDimens.fontLg,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    StarRating(rating: provider.avgRating, maxStars: 5),
                  ],
                ),
              ),
            ],
          ),

          if (!data.hasReviewed)
            PrimaryButton(
              onPressed: () {
                showLeaveAReviewDialog(
                  context,
                  jobID: data.id,
                  providerName: provider.businessName ?? "N/A",
                  serviceName: data.title,
                );
              },
              label: "Leave a Review",
              width: double.infinity,
              height: 44,
              color: Colors.white,
              textColor: AppColors.textSecondary,
              isOutlined: true,
              borderSide: const BorderSide(
                color: AppColors.cardBorder,
                width: 1,
              ),
            ),
        ],
      );
    }

    return Row(
      spacing: AppDimens.md,
      children: [
        ProfilePic(
          imageUrl: provider.avatarUrl ?? "",
          placeholder: provider.businessName ?? "N/A",
          width: 48,
          height: 48,
          imageCircular: true,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimens.smMd,
          children: [
            Row(
              spacing: AppDimens.md,
              children: [
                Text(
                  provider.businessName ?? "N/A",
                  style: const TextStyle(
                    fontSize: AppDimens.fontLg,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                StarRating(rating: provider.avgRating, maxStars: 5),
              ],
            ),
            Text(
              provider.businessName ?? "N/A",
              style: const TextStyle(
                fontSize: AppDimens.fontMd,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const Spacer(),
        if (!data.hasReviewed)
          PrimaryButton(
            onPressed: () {
              showLeaveAReviewDialog(
                context,
                jobID: data.id,
                providerName: provider.businessName ?? "N/A",
                serviceName: data.title,
              );
            },
            label: "Leave a Review",
            width: 180,
            height: 44,
            color: Colors.white,
            textColor: AppColors.textSecondary,
            isOutlined: true,
            borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
          ),
      ],
    );
  }
}

class BudgetStatusColumn extends StatelessWidget {
  final double? topBidPrice;
  final double? offerPrice;
  final String? status;
  final String? currency;
  final TextStyle? labelStyle;

  const BudgetStatusColumn({
    super.key,
    required this.topBidPrice,
    required this.offerPrice,
    required this.status,
    this.currency,
    this.labelStyle,
  });

  @override
  Widget build(BuildContext context) {
    double? displayPrice;
    String? bottomText;

    switch (status) {
      case 'posted':
        displayPrice = null;
        bottomText = null;
        break;
      case 'bidding':
        displayPrice = topBidPrice;
        bottomText = 'Top Bid';
        break;
      case 'selected':
      case 'in_progress':
      case 'completed':
        displayPrice = offerPrice;
        bottomText = 'Offer Accepted';
        break;
      default:
        displayPrice = topBidPrice;
        bottomText = status?.toUpperCase();
    }

    final isHorizontal = LayoutUtils.isMobileOrTablet(context);

    if (displayPrice == null && bottomText == null) {
      return const SizedBox.shrink();
    }

    final List<Widget> children = [
      if (displayPrice != null)
        Text(
          currencyFormat(currency ?? "AUD", displayPrice),
          style: const TextStyle(
            fontSize: AppDimens.fontLg,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      if (isHorizontal && displayPrice != null && bottomText != null)
        const SizedBox(width: 8),
      if (bottomText != null)
        Text(
          bottomText,
          style:
              labelStyle ??
              TextStyle(
                fontSize: AppDimens.fontMd,
                color: AppColors.textSecondary,
              ),
        ),
    ];

    return Flex(
      direction: isHorizontal ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: isHorizontal
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisAlignment: isHorizontal
          ? MainAxisAlignment.spaceBetween
          : MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: isHorizontal ? children.reversed.toList() : children,
    );
  }
}
