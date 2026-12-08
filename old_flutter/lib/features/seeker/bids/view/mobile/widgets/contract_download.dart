import 'dart:io';

import 'package:dio/dio.dart';
import 'package:downloadsfolder/downloadsfolder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/snack_bar.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_contract_pdf/get_contract_pdf_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/accept_offer_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class ContractDownload extends StatelessWidget {
  const ContractDownload({super.key, required this.jobId});

  final String jobId;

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
              DialogHeader(title: "Contract Paper"),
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
        Icon(Icons.check_circle_outline, color: AppColors.primary, size: 100),
        Text(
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
                padding: EdgeInsets.symmetric(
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
                      children: [
                        Row(
                          children: const [
                            Text(
                              "Contract Paper",
                              style: TextStyle(
                                fontSize: AppDimens.fontMd,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            // SizedBox(width: 8),
                            // Text(
                            //   "128 KB",
                            //   style: TextStyle(
                            //     fontSize: AppDimens.fontSm,
                            //     fontWeight: FontWeight.w400,
                            //     color: AppColors.textSecondary,
                            //   ),
                            // ),
                          ],
                        ),
                        const Text(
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
  final String jobId;
  const _Actions({required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      spacing: AppDimens.md,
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
        Expanded(
          child: PrimaryButton(
            label: "Download",
            onPressed: () => _onDownload(context, ref),
          ),
        ),
      ],
    );
  }

  Future<void> _onDownload(BuildContext context, WidgetRef ref) async {
    try {
      final pdRfBytes = await ref
          .read(acceptOfferViewModelProvider.notifier)
          .getContractPDFDownload(request: GetContractPdfRequest(jobID: jobId));

      final directory = await getTemporaryDirectory();

      final tempFilePath = '${directory.path}/contract-$jobId.pdf';
      final tempFile = File(tempFilePath);
      await tempFile.writeAsBytes(pdRfBytes);

      await copyFileIntoDownloadFolder(tempFilePath, "contract-$jobId.pdf");

      if (context.mounted) {
        context.pop();
        context.showSuccess("Contract successfully saved in Downloads.");
      }
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data['message'] ?? "Failed to download contract";
      if (context.mounted) {
        context.pop();
        context.showError(errorMessage);
      }
    } catch (e) {
      if (context.mounted) {
        context.pop();
        context.showError("Failed to download contract: $e");
      }
    }
  }
}
