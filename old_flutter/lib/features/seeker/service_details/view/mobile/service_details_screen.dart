import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/core/extensions/title_case.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_read_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/web/service_details_page.dart';
import 'package:service_marketplace_au_frontend/shared/constants/payment_status.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/task_brief_info.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_dimens.dart';
import '../../../../../core/extensions/time_ago.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../routing/route_names.dart';
import '../../../../../shared/constants/service_status.dart';
import '../../../../../shared/widgets/photo_gallery.dart';
import '../../../../../shared/widgets/primary_button.dart';
import '../../../bids/view/mobile/widgets/contract_download.dart';
import '../../model/get_service_detail/get_service_detail_response_data.dart';
import '../../model/put_update_service_detail/put_update_service_detail_request.dart';
import '../../viewmodel/service_viewmodel.dart';
import 'cancel_requested_service.dart';
import 'widgets/refund_request_screen.dart';
import 'widgets/service_stepper.dart';

class ServiceDetailsScreen extends ConsumerStatefulWidget {
  const ServiceDetailsScreen({super.key, this.id});

  final String? id;

  @override
  ConsumerState<ServiceDetailsScreen> createState() =>
      _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends ConsumerState<ServiceDetailsScreen> {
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
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(serviceDetailProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final effectiveJobId =
        widget.id ?? (GoRouterState.of(context).extra as String? ?? "");

    final serviceDetailAsync = ref.watch(serviceDetailProvider(effectiveJobId));

    return Scaffold(
      appBar: AppBar(
        title: Text('Service Details'),
        leading: InkWell(
          child: Icon(Icons.arrow_back_ios_new_rounded),
          onTap: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: serviceDetailAsync.when(
          data: (response) {
            if (response == null) {
              return const Center(child: Text("Service not found"));
            }

            final data = response.data;
            currentStep = _mapStatusToStep(data.status);

            return buildContent(data);
          },

          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text("Error: $err")),
        ),
      ),
    );
  }

  Widget buildContent(GetServiceDetailResponseData data) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.lg,
      ),
      decoration: BoxDecoration(color: Colors.white),
      child: SingleChildScrollView(
        child: Column(
          children: [
            ServiceStepper(currentStep: data.status),

            _DetailSection(currentStep: currentStep, data: data),
          ],
        ),
      ),
    );
  }
}

class _DetailSection extends ConsumerWidget {
  const _DetailSection({required this.data, this.currentStep = 0});

  final int currentStep;
  final GetServiceDetailResponseData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: AppDimens.lg),

        Row(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                data.title.capitalize,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: AppColors.textPrimary,
                  fontStyle: FontStyle.normal,
                ),
              ),
            ),

            Text(
              data.createdAt.timeAgo,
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

        SizedBox(height: 10),
        TaskBriefInfoRow(
          locationText: data.locationText,
          budgetPrice: data.totalBudget,
          currency: data.currency,
          categoryName: data.category['name'] ?? '',
        ),

        SizedBox(height: AppDimens.lg),

        _buildDivider(),

        SizedBox(height: AppDimens.lg),

        _buildDescriptionSection(data.description),

        if (data.refund != null) ...[
          SizedBox(height: AppDimens.lg),

          _buildRefundReasonSection(data.refund!.reason.toTitleCaseFromSnake),
          SizedBox(height: AppDimens.lg),

          _buildRefundCommentSection(data.refund!.comment ?? "No Comment"),
        ],

        SizedBox(height: AppDimens.lg),

        _buildDivider(),

        SizedBox(height: AppDimens.lg),

        if (data.paymentStatus == PaymentStatus.refunded) ...[
          if (data.refund?.attachments != null &&
              data.refund!.attachments!.isNotEmpty)
            FutureBuilder<List<PutUpdateAJobPhoto>>(
              future: Future.wait(
                (data.refund?.attachments ?? []).asMap().entries.map((
                  entry,
                ) async {
                  final index = entry.key;
                  final url = entry.value;

                  // Pass URL through FileReadHelper to get the SAS read URL
                  final readUrl = await FileReadHelper().getReadUrl(url);

                  return PutUpdateAJobPhoto(fileUrl: readUrl, sortOrder: index);
                }),
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError ||
                    !snapshot.hasData ||
                    snapshot.data!.isEmpty) {
                  return const SizedBox.shrink();
                }

                return _buildPhotoGallery(snapshot.data!);
              },
            ),
        ] else ...[
          if (data.photos.isNotEmpty)
            _buildPhotoGallery(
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
        if (data.photos.isNotEmpty) SizedBox(height: AppDimens.lg),

        if (data.photos.isNotEmpty) _buildDivider(),

        SizedBox(height: AppDimens.lg),

        if (data.status == ServiceStatus.bidding &&
            data.paymentStatus != PaymentStatus.refunded)
          Row(
            children: [
              Text(
                'Bids Received',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.primary,
                  fontStyle: FontStyle.normal,
                ),
              ),

              Spacer(),

              Text(
                'Top Bid: ',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.normal,
                ),
              ),

              Text(
                '\$${data.topBidPrice}',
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

        if (data.paymentStatus == PaymentStatus.refunded)
          Row(
            children: [
              Text(
                'Refunded',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.primary,
                  fontStyle: FontStyle.normal,
                ),
              ),

              Spacer(),

              Text(
                currencyFormat(data.currency, data.refund?.amount ?? 0),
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

        SizedBox(height: AppDimens.lg),

        if (data.status == ServiceStatus.bidding)
          PrimaryButton(
            label: 'View Bids',
            onPressed: () {
              final id = data.id;
              final currentPath = GoRouterState.of(context).uri.path;

              context.push('$currentPath/bids', extra: id);
            },
          ),

        if (data.status == ServiceStatus.posted)
          PrimaryButton(
            label: 'Edit Service',
            prefixIcon: Icons.edit,
            onPressed: () {
              final currentPath = GoRouterState.of(context).uri.path;
              context.push('$currentPath/edit-service-details');
            },
          ),
        if (data.status == ServiceStatus.posted) ...[
          SizedBox(height: AppDimens.lg),
          PrimaryButton(
            label: 'Delete Job',
            prefixIcon: Icons.delete_outline,
            isOutlined: true,
            textColor: AppColors.error,
            borderSide: BorderSide(color: AppColors.error, width: 1.0),
            onPressed: () async {
              final currentPath = GoRouterState.of(context).uri.path;
              final isDeleted = await showDeleteJobConfirmationDialog(
                context,
                ref,
                data.id,
              );

              if (isDeleted && context.mounted) {
                if (currentPath.startsWith('${RouteNames.seekerServices}/')) {
                  context.go(RouteNames.seekerServices);
                } else if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(RouteNames.seekerHome);
                }
              }
            },
          ),
        ],
        if ((data.status == ServiceStatus.inProgress ||
                data.status == ServiceStatus.selected) &&
            data.subscriptionActive &&
            data.paymentStatus != PaymentStatus.refunded)
          Column(
            children: [
              if (!data.shortTerm)
                PrimaryButton(
                  label: 'Cancel Subscription',
                  isOutlined: true,
                  onPressed: () {
                    final currentPath = GoRouterState.of(context).uri.path;
                    context.push('$currentPath/cancel-subscription');
                  },
                ),

              if (!data.hasReviewed &&
                  data.status == ServiceStatus.completed) ...[
                SizedBox(height: AppDimens.md),
                PrimaryButton(
                  label: 'Leave a Review',
                  onPressed: () {
                    final currentPath = GoRouterState.of(context).uri.path;
                    final providerName =
                        (data.selectedProviderInfo?.businessName ?? '').trim();
                    final encodedProvider = Uri.encodeComponent(
                      providerName.isEmpty ? 'Provider' : providerName,
                    );
                    final serviceTitle = data.title.trim();
                    final encodedService = Uri.encodeComponent(
                      serviceTitle.isEmpty ? 'Service' : serviceTitle,
                    );
                    context.push(
                      '$currentPath/service-review/$encodedProvider/$encodedService',
                    );
                  },
                ),
              ],
            ],
          ),
        if (data.shortTerm == false &&
            (data.paymentStatus == PaymentStatus.subscriptionOngoing ||
                data.paymentStatus == PaymentStatus.succeeded)) ...[
          SizedBox(height: AppDimens.md),

          PrimaryButton(
            label: 'Download Contract',
            onPressed: () {
              _showContractDownloadDialog(context, serviceId: data.id);
            },
          ),
        ],

        if (data.status == ServiceStatus.completed &&
            data.paymentStatus != PaymentStatus.refunded) ...[
          SizedBox(height: AppDimens.md),
          PrimaryButton(
            label: 'Request for Refund',
            onPressed: () {
              _showRequestRefundDialog(context: context, serviceId: data.id);
            },
          ),
        ],

        if ((data.status == ServiceStatus.inProgress ||
                data.status == ServiceStatus.selected) &&
            data.shortTerm == true) ...[
          SizedBox(height: AppDimens.md),
          PrimaryButton(
            label: 'Cancel Requested Service',
            onPressed: () {
              _showCancelRequestedServiceDialog(
                context: context,
                serviceId: data.id,
              );
            },
          ),
        ],
      ],
    );
  }

  Divider _buildDivider() => Divider(thickness: .5, color: Color(0xFFD9D9D9));

  Container _buildVerticalDivider() {
    return Container(
      height: 30,
      width: 1,
      color: AppColors.textSecondary,
      margin: EdgeInsets.symmetric(horizontal: 5),
    );
  }

  Future<bool?> _showContractDownloadDialog(
    BuildContext context, {
    required String serviceId,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => ContractDownload(jobId: serviceId),
    );
  }

  Future<bool?> _showRequestRefundDialog({
    required BuildContext context,
    required String serviceId,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) =>
          RefundRequestScreen(serviceId: serviceId),
    );
  }

  Future<bool?> _showCancelRequestedServiceDialog({
    required BuildContext context,
    required String serviceId,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) =>
          CancelRequestedServiceScreen(serviceId: serviceId),
    );
  }
}

Widget _buildDescriptionSection(String description) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppDimens.md,
    children: [
      _buildSectionTitle(title: 'Task Description'),

      Text(
        description,
        style: GoogleFonts.inter(
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );
}

Widget _buildRefundReasonSection(String comment) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppDimens.md,
    children: [
      _buildSectionTitle(title: 'Refund Reason'),

      Text(
        comment,
        style: GoogleFonts.inter(
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );
}

Widget _buildRefundCommentSection(String comment) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppDimens.md,
    children: [
      _buildSectionTitle(title: 'Refund Description'),

      Text(
        comment,
        style: GoogleFonts.inter(
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );
}

Text _buildSectionTitle({required String title}) {
  return Text(
    title,
    softWrap: true,
    style: GoogleFonts.inter(
      fontSize: AppDimens.fontLg,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
    ),
  );
}

Widget _buildPhotoGallery(List<PutUpdateAJobPhoto> photos) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppDimens.md,
    children: [
      _buildSectionTitle(title: 'Photos'),

      PhotoGallery(
        isEditMode: false,
        imageUrls: photos.map((p) => p.fileUrl).toList(),
      ),
    ],
  );
}
