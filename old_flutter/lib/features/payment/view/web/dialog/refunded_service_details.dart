import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/title_case.dart';
import 'package:service_marketplace_au_frontend/core/utils/extensions.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_read_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_service_detail/get_service_detail_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showRefundedServiceDetailsDialog(
  BuildContext context, {
  required String jobId,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => RefundedServiceDetails(jobId: jobId),
  );
}

class RefundedServiceDetails extends ConsumerWidget {
  final String jobId;
  const RefundedServiceDetails({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceAsync = ref.watch(serviceDetailProvider(jobId));

    return Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppDimens.mdLg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 400,
          maxWidth: 512,
          minHeight: 500,
          maxHeight: 720,
        ),

        child: Container(
          width: 700,
          padding: const EdgeInsets.all(AppDimens.fontXl),
          child: Column(
            spacing: AppDimens.md,
            children: [
              const DialogHeader(
                title: "Refunded Service Details",
                subtitle: "See the task details that has been refunded",
                showSubtitle: true,
                showDivider: true,
              ),
              Expanded(
                child: serviceAsync.when(
                  data: (response) => _ServiceDetails(data: response!.data),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text("Error: $err")),
                ),
              ),
              const _Actions(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceDetails extends StatelessWidget {
  final GetServiceDetailResponseData data;
  const _ServiceDetails({required this.data});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.md,
        children: [
          if (data.refund == null)
            Center(child: Text("No Data Found"))
          else ...[
            _TaskInfoSection(data: data),
            const Divider(thickness: 1, color: Color(0xFFD9D9D9)),
            _refundReason(
              data.refund?.reason.toTitleCaseFromSnake ?? "No Reason",
            ),

            const Divider(thickness: 1, color: Color(0xFFD9D9D9)),
            _taskDescription(data.refund?.comment ?? "No Description"),
            if (data.refund!.attachments != null &&
                data.refund!.attachments!.isNotEmpty) ...[
              const Divider(thickness: 1, color: Color(0xFFD9D9D9)),
              _photoGallery(data.refund!.attachments),
            ],
            const Divider(thickness: 1, color: Color(0xFFD9D9D9)),
            Row(
              children: [
                Text(
                  "Refunded",
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: AppDimens.fontLg,
                  ),
                ),
                Spacer(),
                Text(currencyFormat(data.currency, data.refund?.amount ?? 0)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

Widget _refundReason(String? refundReason) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppDimens.md,
    children: [
      Text(
        "Refund Reason",
        softWrap: true,
        style: TextStyle(
          fontSize: AppDimens.fontXl,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      Text(
        refundReason ?? "No reason provided.",
        style: TextStyle(
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );
}

Widget _taskDescription(String? description) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppDimens.md,
    children: [
      Text(
        "Description",
        softWrap: true,
        style: TextStyle(
          fontSize: AppDimens.fontXl,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      Text(
        description ?? "No description available.",
        style: TextStyle(
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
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

class _TaskInfoSection extends StatelessWidget {
  final GetServiceDetailResponseData data;
  const _TaskInfoSection({required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.md,
      children: [
        Text(
          data.title,
          style: TextStyle(
            fontSize: AppDimens.fontXl3,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        _taskInfoRow(title: "Location:", value: data.locationText),
        _taskInfoRow(title: "Category:", value: data.category['name'] ?? "N/A"),
        _taskInfoRow(
          title: "Duration:",
          value:
              "${data.serviceDuration.toTitleCaseFromSnake}${data.scheduledDays?.isNotEmpty == true ? " (${data.scheduledDays!.join(', ')})" : ""}",
        ),
        _taskInfoRow(
          title: "Offer Accepted",
          value: currencyFormat("AUD", data.acceptedOfferPrice ?? 0),
        ),
      ],
    );
  }
}

Widget _taskInfoRow({required String title, required String value}) {
  return Row(
    children: [
      SizedBox(
        width: 150,
        child: Text(
          title,
          style: TextStyle(
            fontSize: AppDimens.fontMd,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
      ),
      Text(
        value,
        style: TextStyle(
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    ],
  );
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppDimens.xl,
      children: [
        Expanded(
          child: PrimaryButton(
            label: "Cancel",
            onPressed: () {
              context.pop();
            },
            isOutlined: true,
            textColor: AppColors.textSecondary,
            borderSide: BorderSide(color: AppColors.cardBorder, width: 1),
          ),
        ),
      ],
    );
  }
}
