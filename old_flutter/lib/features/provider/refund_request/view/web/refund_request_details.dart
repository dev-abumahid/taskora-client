import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/view/web/dialog/reject_refund_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests_detail/get_refund_requests_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests_detail/get_refund_requests_detail_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/post_process_refund_requests/post_process_refund_requests_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/viewmodel/refund_request_viewmodel.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_read_helper.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/service_info.dart';

class RefundRequestDetails extends ConsumerWidget {
  final String refundId;
  const RefundRequestDetails({super.key, required this.refundId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    return Padding(
      padding: EdgeInsets.all(isMobileOrTablet ? AppDimens.md : AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.xl,
        children: [
          PageBar(
            title: "Refund Request Details",
            onBack: () {
              context.pop();
            },
          ),
          Expanded(
            child: FutureBuilder(
              future: ref
                  .read(refundRequestViewModelProvider.notifier)
                  .getRefundRequestsDetail(
                    request: GetRefundRequestsDetailsRequest(id: refundId),
                  ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  final error = snapshot.error;
                  String errorMessage = 'An error occurred.';
                  if (error is DioException &&
                      (error.response?.statusCode == 400 ||
                          error.response?.statusCode == 404)) {
                    final message = error.response?.data?['message'];
                    if (message is String) {
                      errorMessage = message;
                    } else if (message is List && message.isNotEmpty) {
                      errorMessage = message.join(', ');
                    } else {
                      errorMessage = error.message ?? error.toString();
                    }
                  } else {
                    errorMessage = error.toString();
                  }
                  return Center(child: Text("Error: $errorMessage"));
                }
                final data = snapshot.data?.data;
                if (data == null) {
                  return const Center(child: Text("No details found"));
                }
                return _RefundRequestContent(data: data);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RefundRequestContent extends StatelessWidget {
  final GetRefundRequestsDetailResponseData data;
  const _RefundRequestContent({required this.data});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        spacing: AppDimens.md,
        children: [
          _ServiceInfo(
            job: data.job,
            amount: data.amount,
            status: data.status,
            createdAt: data.createdAt.toIso8601String(),
          ),
          _ServiceRefundDetails(data: data),
        ],
      ),
    );
  }
}

class _ServiceRefundDetails extends StatelessWidget {
  final GetRefundRequestsDetailResponseData data;
  const _ServiceRefundDetails({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: Colors.white,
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
        spacing: AppDimens.md,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DialogHeader(title: "Refund Information", showClose: false),
          _seekerInfo(
            context,
            name: data.client.name,
            email: data.client.email,
            avatarURL: data.client.avatarUrl ?? "",
          ),
          _refundReason(_mapRefundReason(data.reason)),
          const Divider(thickness: 1, color: Color(0xFFD9D9D9)),
          _taskCommentAdditional(data.comments),
          if (data.attachments.isNotEmpty) ...[
            const Divider(thickness: 1, color: Color(0xFFD9D9D9)),
            _photoGallery(data.attachments),
          ],
          if (data.status.toLowerCase() == 'pending')
            _ActionButtons(refundID: data.id, paymentId: data.paymentId),
        ],
      ),
    );
  }
}

String _mapRefundReason(String reason) {
  const reasonMap = {
    "poor_service_quality": "Poor service quality",
    "wrong_service_provided": "Service not as described",
    "service_not_completed": "Work incomplete",
    "provider_no_show": "Provider no show",
    "safety_concern": "Safety concern",
    "other": "Other",
  };
  return reasonMap[reason] ?? reason.replaceAll('_', ' ');
}

Widget _seekerInfo(
  BuildContext context, {
  required String name,
  required String email,
  required String avatarURL,
}) {
  return Row(
    spacing: AppDimens.mdLg,
    children: [
      ProfilePic(
        imageUrl: avatarURL,
        placeholder: name,
        width: 48,
        height: 48,
        imageCircular: true,
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.sm,
        children: [
          Row(
            spacing: AppDimens.md,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontSize: AppDimens.fontLg,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          Text(
            email,
            style: TextStyle(
              fontSize: AppDimens.fontMd,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    ],
  );
}

Widget _refundReason(String? refundReason) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppDimens.md,
    children: [
      Text(
        "Reason for Refund",
        softWrap: true,
        style: TextStyle(
          fontSize: AppDimens.fontXl,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      Text(
        refundReason ?? "No reason provided.",
        style: const TextStyle(
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );
}

Widget _taskCommentAdditional(String? comment) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppDimens.md,
    children: [
      Text(
        "Additional Comment",
        softWrap: true,
        style: TextStyle(
          fontSize: AppDimens.fontXl,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      Text(
        comment ?? "No comment available.",
        style: const TextStyle(
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );
}

Widget _photoGallery(List<dynamic>? photos) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppDimens.md,
    children: [
      Text(
        "Photos",
        softWrap: true,
        style: TextStyle(
          fontSize: AppDimens.fontXl,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      FutureBuilder<List<String>>(
        future: Future.wait(
          (photos?.cast<String>() ?? []).map(
            (url) => FileReadHelper().getReadUrl(url),
          ),
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final imageUrls = snapshot.data ?? [];
          return PhotoGallery(isEditMode: false, imageUrls: imageUrls);
        },
      ),
    ],
  );
}

class _ServiceInfo extends StatelessWidget {
  final RefundJob job;
  final double amount;
  final String status;
  final String? createdAt;
  const _ServiceInfo({
    required this.job,
    required this.amount,
    required this.status,
    this.createdAt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: Colors.white,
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
          DialogHeader(title: "Service Details", showClose: false),
          ServiceListItemInfo(
            status: status,
            title: job.title,
            createdAt: createdAt,
            locationText: job.locationText,
            budgetPrice: amount,
            categoryName: job.category,
            description: job.description,
            currency: "AUD",
          ),
        ],
      ),
    );
  }
}

class _ActionButtons extends ConsumerWidget {
  final String refundID;
  final String paymentId;
  const _ActionButtons({required this.refundID, required this.paymentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(refundRequestViewModelProvider);
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return Flex(
      direction: isMobile ? Axis.vertical : Axis.horizontal,
      mainAxisAlignment: isMobile
          ? MainAxisAlignment.start
          : MainAxisAlignment.end,
      spacing: AppDimens.md,
      children: [
        PrimaryButton(
          label: "Reject",
          onPressed: () {
            showRejectRequestRefundDialog(context, refundId: refundID);
          },
          isOutlined: true,
          width: isMobile ? double.infinity : 160,
          height: 44,
          prefixIcon: Icons.close,
          textColor: AppColors.error,
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        PrimaryButton(
          label: "Process Refund",
          isLoading: state.isLoading,
          onPressed: () async {
            // Capture the messenger before the async gap to avoid
            // "looking up deactivated widget" errors.
            final messenger = ScaffoldMessenger.of(context);
            try {
              await ref
                  .read(refundRequestViewModelProvider.notifier)
                  .processRefundRequest(
                    request: PostProcessRefundRequestsRequest(
                      paymentId: paymentId,
                    ),
                  );

              messenger.showSnackBar(
                const SnackBar(content: Text('Refund processed successfully')),
              );

              if (context.mounted) {
                context.pop();
              }
            } catch (e) {
              String errorMessage = 'Failed to process refund.';
              if (e is DioException) {
                final message = e.response?.data?['message'];
                if (message is String) {
                  errorMessage = message;
                } else if (message is List && message.isNotEmpty) {
                  errorMessage = message.join(', ');
                } else {
                  errorMessage = e.message ?? e.toString();
                }
              } else {
                errorMessage = e.toString();
              }
              messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
            }
          },
          width: isMobile ? double.infinity : 180,
          height: 44,
          postIcon: Icons.arrow_forward_ios_outlined,
        ),
      ],
    );
  }
}
