import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_contract_pdf/get_contract_pdf_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/accept_offer_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

// 💡 Corrected conditional import path using package URI
import 'package:service_marketplace_au_frontend/core/utils/pdf_downloader_stub.dart'
    if (dart.library.js_interop) 'package:service_marketplace_au_frontend/core/utils/pdf_downlaoder_web.dart';

Future<bool?> showContractPaperDialog(BuildContext context, {String? jobId}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => ContractPaperDialog(jobId: jobId),
  );
}

class ContractPaperDialog extends StatelessWidget {
  final String? jobId;
  const ContractPaperDialog({super.key, this.jobId});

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
          maxHeight: 720,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppDimens.lg),
          child: Column(
            spacing: AppDimens.mdLg,
            mainAxisSize: MainAxisSize.min,
            children: [
              const DialogHeader(title: "Contract Paper"),
              const Expanded(child: _ContractForm()),
              _Actions(jobId: jobId),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContractForm extends StatelessWidget {
  const _ContractForm();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppDimens.md,
      children: [
        const Icon(
          Icons.check_circle_outline,
          color: AppColors.primary,
          size: 100,
        ),
        const Text(
          "Contract Paper Generated",
          style: TextStyle(
            fontSize: AppDimens.fontXl,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        Expanded(
          child: Center(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE8E8E8),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              ),
              alignment: Alignment.center,
              child: Container(
                margin: const EdgeInsets.all(AppDimens.md),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.mdLg,
                  vertical: AppDimens.md,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset("assets/images/pdf_icon.png"),
                    const SizedBox(width: AppDimens.md),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Contract Paper",
                          style: TextStyle(
                            fontSize: AppDimens.fontMd,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          "File Uploaded",
                          style: TextStyle(
                            fontSize: AppDimens.fontMd,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Actions extends ConsumerWidget {
  final String? jobId;
  const _Actions({this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isMobile = LayoutUtils.isMobile(context);

    return Flex(
      direction: isMobile ? Axis.vertical : Axis.horizontal,
      crossAxisAlignment: isMobile
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      spacing: isMobile ? AppDimens.md : AppDimens.xl,
      children: [
        // On mobile: Primary action (Download) first, then Cancel below.
        // Expanded is used only on Desktop so buttons share equal width.
        if (kIsWeb)
          _buildExpandedIfNeeded(
            isMobile: isMobile,
            child: PrimaryButton(
              label: "Download PDF",
              postIcon: Icons.arrow_forward_ios,
              width: isMobile ? double.infinity : null,
              onPressed: () => _handleDownload(context, ref),
            ),
          ),
        _buildExpandedIfNeeded(
          isMobile: isMobile,
          child: PrimaryButton(
            label: "Cancel",
            onPressed: () => context.pop(),
            isOutlined: true,
            width: isMobile ? double.infinity : null,
            textColor: AppColors.textSecondary,
            borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
          ),
        ),
      ],
    );
  }

  // Helper wrapper for Desktop width distribution
  Widget _buildExpandedIfNeeded({
    required bool isMobile,
    required Widget child,
  }) {
    return isMobile ? child : Expanded(child: child);
  }

  Future<void> _handleDownload(BuildContext context, WidgetRef ref) async {
    try {
      final pdRfBytes = await ref
          .read(acceptOfferViewModelProvider.notifier)
          .getContractPDFDownload(
            request: GetContractPdfRequest(jobID: jobId ?? ''),
          );

      downloadPdfBytes(pdRfBytes, "contract-${jobId ?? 'paper'}.pdf");
    } on DioException catch (e) {
      if (!context.mounted) return;
      final message =
          e.response?.data?['message']?.toString() ??
          "Failed to download contract";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to download contract: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
}
