import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/time_ago.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_read_helper.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests_detail/get_refund_requests_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/get_refund_requests_detail/get_refund_requests_detail_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/post_process_refund_requests/post_process_refund_requests_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/viewmodel/refund_request_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:timeago/timeago.dart' as timeago;

class ProviderRefundDetailsPage extends ConsumerStatefulWidget {
  final String refundId;
  const ProviderRefundDetailsPage({super.key, required this.refundId});

  @override
  ConsumerState<ProviderRefundDetailsPage> createState() =>
      _ProviderRefundDetailsPageState();
}

class _ProviderRefundDetailsPageState
    extends ConsumerState<ProviderRefundDetailsPage> {
  late Future<GetRefundRequestsDetailResponseData?> _detailFuture;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  void _loadDetails() {
    _detailFuture = ref
        .read(refundRequestViewModelProvider.notifier)
        .getRefundRequestsDetail(
          request: GetRefundRequestsDetailsRequest(id: widget.refundId),
        )
        .then((value) => value.data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SecondaryAppBar(title: "Refund Request Details"),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FutureBuilder<GetRefundRequestsDetailResponseData?>(
          future: _detailFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final error = snapshot.error;
              String errorMessage = 'An error occurred.';
              if (error is DioException) {
                errorMessage =
                    error.response?.data?['message'] ??
                    error.message ??
                    error.toString();
              } else {
                errorMessage = error.toString();
              }
              return Center(child: Text("Error: $errorMessage"));
            }
            final data = snapshot.data;
            if (data == null) {
              return const Center(child: Text("No details found"));
            }
            return _buildBody(data);
          },
        ),
      ),
    );
  }

  Widget _buildBody(GetRefundRequestsDetailResponseData data) {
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
                const SizedBox(height: AppDimens.lg),

                // Service Details Section
                _buildSectionTitle("Service Details"),
                const SizedBox(height: AppDimens.lg),

                // Job Title and Time Ago
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        data.job.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimens.sm),
                    Text(
                      data.createdAt.toIso8601String().timeAgo,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.md),

                // Location | Duration | Category
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      data.job.locationText,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    _buildVerticalDivider(),
                    Text(
                      "\$${data.amount}",
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    _verticalDivider(),
                    Flexible(
                      child: Text(
                        data.job.category,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF3366CC),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.lg),

                // Task Description
                _buildLabel("Task Description"),
                const SizedBox(height: AppDimens.sm),
                Text(
                  data.job.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppDimens.xl2),

                // Refund Information Section
                _buildSectionTitle("Refund Information"),
                const SizedBox(height: AppDimens.lg),

                // Client Info Row
                Row(
                  children: [
                    ProfilePic(
                      imageUrl: data.client.avatarUrl ?? "",
                      placeholder: data.client.name,
                      width: 50,
                      height: 50,
                      imageCircular: true,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.client.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          data.client.email,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.lg),

                // Reason for Refund
                _buildLabel("Reason for Refund"),
                const SizedBox(height: 4),
                Text(
                  _mapRefundReason(data.reason),
                  style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                ),
                const SizedBox(height: AppDimens.lg),

                // Detailed Reason
                Text(
                  _mapRefundReason(data.reason),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimens.sm),
                Text(
                  data.comments,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppDimens.lg),

                // Photos Section
                if (data.attachments.isNotEmpty)
                  Column(
                    crossAxisAlignment: .start,
                    children: [
                      _photoGallery(data.attachments),
                      const SizedBox(height: AppDimens.xl2),
                    ],
                  ),
              ],
            ),
          ),
        ),

        // Fixed bottom buttons (only if pending)
        if (data.status.toLowerCase() == 'pending') _buildActionButtons(data),
      ],
    );
  }

  Widget _photoGallery(List<String>? photos) {
    if (photos == null || photos.isEmpty) {
      return const SizedBox.shrink();
    }

    // Create an instance of FileReadHelper (or inject/reuse your existing instance)
    final fileReadHelper = FileReadHelper();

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
          // Resolves all SAS URLs in parallel
          future: Future.wait(
            photos.map((url) => fileReadHelper.getReadUrl(url)),
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return const SizedBox.shrink();
            }

            return PhotoGallery(imageUrls: snapshot.data!);
          },
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 1,
          width: double.infinity,
          color: const Color(0xFFEBF0FA),
        ),
      ],
    );
  }

  Widget _buildLabel(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      height: 14,
      width: 1,
      color: Colors.grey.shade300,
    );
  }

  Widget _verticalDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      height: 14,
      width: 1,
      color: Colors.grey.shade300,
    );
  }

  Widget _buildActionButtons(GetRefundRequestsDetailResponseData data) {
    final state = ref.watch(refundRequestViewModelProvider);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.screenHPadding,
        vertical: AppDimens.md,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrimaryButton(
            label: "Reject",
            onPressed: () async {
              final result = await context.push(
                RouteNames.providerRefundRequest +
                    RouteNames.providerRefundRequestReject.replaceAll(
                      ":refundId",
                      data.id,
                    ),
              );
              if (result == true) _loadDetails();
            },
            width: double.infinity,
            height: 52,
            textColor: AppColors.error,
            color: AppColors.error.withValues(alpha: 0.1),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: "Process Refund",
            isLoading: state.isLoading,
            onPressed: () => _handleProcessRefund(data.paymentId),
            width: double.infinity,
            height: 52,
          ),
        ],
      ),
    );
  }

  Future<void> _handleProcessRefund(String paymentId) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(refundRequestViewModelProvider.notifier)
          .processRefundRequest(
            request: PostProcessRefundRequestsRequest(paymentId: paymentId),
          );

      messenger.showSnackBar(
        const SnackBar(content: Text('Refund processed successfully')),
      );

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      String errorMessage = 'Failed to process refund.';
      if (e is DioException) {
        errorMessage =
            e.response?.data?['message']?.toString() ??
            e.message ??
            e.toString();
      } else {
        errorMessage = e.toString();
      }
      messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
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
}
