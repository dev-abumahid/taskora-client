import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_cancel_service_preview/get_cancel_service_preview_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_cancel_service_preview/get_cancel_service_preview_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_cancel_service/post_cancel_service_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showCancelRequestedServiceDialog(
  BuildContext context,
  String jobId,
) {
  return showDialog<bool>(
    context: context,
    builder: (_) => CancelRequestedServiceDialog(jobId: jobId),
  );
}

class CancelRequestedServiceDialog extends ConsumerStatefulWidget {
  final String jobId;
  const CancelRequestedServiceDialog({super.key, required this.jobId});

  @override
  ConsumerState<CancelRequestedServiceDialog> createState() =>
      _CancelRequestedServiceDialogState();
}

class _CancelRequestedServiceDialogState
    extends ConsumerState<CancelRequestedServiceDialog> {
  late GetCancelServicePreviewResponseData previewData;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  Future<void> _loadPreview() async {
    try {
      final response = await ref
          .read(serviceDetailViewModelProvider.notifier)
          .getCancelServicePreview(
            request: GetCancelServicePreviewRequest(id: widget.jobId),
          );
      setState(() {
        previewData = response.data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
          padding: const EdgeInsets.all(AppDimens.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DialogHeader(title: "Cancel Service Request"),
              SizedBox(height: AppDimens.xl),
              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else if (errorMessage != null)
                Center(child: Text("Error: $errorMessage"))
              else ...[
                _WarningBox(
                  fee: previewData.cancellationFee,
                  currency: previewData.currency,
                ),
                SizedBox(height: AppDimens.lg),
                _PaymentSection(data: previewData),
                SizedBox(height: AppDimens.xl2),
                _Actions(jobId: widget.jobId),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WarningBox extends StatelessWidget {
  final double fee;
  final String currency;
  const _WarningBox({required this.fee, required this.currency});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimens.mdLg,
        vertical: AppDimens.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        border: Border.all(width: 1, color: AppColors.accent),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Row(
        spacing: AppDimens.md,
        children: [
          Icon(Icons.access_time_filled, color: AppColors.accent),
          Expanded(
            child: RichText(
              softWrap: true,
              text: TextSpan(
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textSecondary,
                ),
                children: [
                  TextSpan(
                    text:
                        "Cancelling within 48 hours of the scheduled service time will incur a ",
                  ),
                  TextSpan(
                    text: "${currencyFormat(currency, fee)} administrative fee",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentSection extends StatelessWidget {
  final GetCancelServicePreviewResponseData data;
  const _PaymentSection({required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppDimens.md,
      children: [
        const _PaymentHeader(),
        _PaymentRow(
          "Total Paid",
          currencyFormat(data.currency, data.paidAmount),
        ),
        _PaymentRow(
          "Administrative fee",
          currencyFormat(data.currency, data.cancellationFee),
        ),
        const Divider(thickness: 1, color: AppColors.cardBorder),
        _PaymentRow(
          "Refund Amount",
          currencyFormat(data.currency, data.refundedAmount),
          isPrimary: true,
        ),
        const _RefundNote(),
      ],
    );
  }
}

class _PaymentHeader extends StatelessWidget {
  const _PaymentHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          "Payment Summary",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppDimens.fontXl2,
            fontWeight: FontWeight.w500,
          ),
        ),
        Spacer(),
      ],
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final String title;
  final String value;
  final bool isPrimary;

  const _PaymentRow(this.title, this.value, {this.isPrimary = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: isPrimary ? AppColors.primary : AppColors.textSecondary,
            fontSize: AppDimens.fontLg,
            fontWeight: FontWeight.w500,
          ),
        ),
        Spacer(),
        Text(
          value,
          style: TextStyle(
            color: isPrimary ? AppColors.primary : AppColors.textPrimary,
            fontSize: AppDimens.fontLg,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _RefundNote extends StatelessWidget {
  const _RefundNote();

  @override
  Widget build(BuildContext context) {
    return Text(
      "The refund will be processed to your original payment method.",
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: AppDimens.fontMd,
        fontWeight: FontWeight.w500,
      ),
      softWrap: true,
    );
  }
}

class _Actions extends ConsumerWidget {
  final String jobId;
  const _Actions({required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = LayoutUtils.isMobile(context);

    final goBackButton = PrimaryButton(
      label: "Go Back",
      onPressed: () {
        Navigator.pop(context);
      },
      isOutlined: true,
      textColor: AppColors.textSecondary,
      borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
    );

    final confirmButton = PrimaryButton(
      label: "Confirm Cancellation",
      onPressed: () async {
        try {
          await ref
              .read(serviceDetailViewModelProvider.notifier)
              .cancelService(request: PostCancelServiceRequest(id: jobId));
          if (context.mounted) {
            Navigator.pop(context, true);
          }
        } on DioException catch (e) {
          String message =
              e.response?.data['message'] ?? "Something went wrong";
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      },
    );

    return Flex(
      direction: isMobile ? Axis.vertical : Axis.horizontal,
      spacing: AppDimens.mdLg,
      // If mobile, make the buttons stretch horizontally instead of vertically
      crossAxisAlignment: isMobile
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        // Only wrap in Expanded if layout is horizontal (desktop/tablet)
        isMobile ? goBackButton : Expanded(child: goBackButton),
        isMobile ? confirmButton : Expanded(child: confirmButton),
      ],
    );
  }
}
