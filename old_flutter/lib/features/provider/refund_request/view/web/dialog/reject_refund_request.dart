import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/patch_reject_refund_requests/patch_reject_refund_requests_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/viewmodel/refund_request_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_models.dart';
import 'package:service_marketplace_au_frontend/features/storage/viewmodel/storage_viewmodel.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_picker_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showRejectRequestRefundDialog(
  BuildContext context, {
  required String refundId,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => RejectRequestRefundDialog(refundID: refundId),
  );
}

class RejectRequestRefundDialog extends ConsumerStatefulWidget {
  final String refundID;
  const RejectRequestRefundDialog({super.key, required this.refundID});

  @override
  ConsumerState<RejectRequestRefundDialog> createState() =>
      _RejectRequestRefundDialogState();
}

class _RejectRequestRefundDialogState
    extends ConsumerState<RejectRequestRefundDialog> {
  late final TextEditingController commentController;
  final List<PlatformFile> _pickedFiles = [];
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    commentController = TextEditingController();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final result = await FilePickerUtils.pickMultipleFiles(
      type: FileType.custom,
      allowedExtensions: AppConstants.allowedImageExtensions,
    );
    if (result != null) {
      setState(() => _pickedFiles.addAll(result));
    }
  }

  void _removeFile(int index) {
    setState(() => _pickedFiles.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(refundRequestViewModelProvider);
    return Dialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      insetPadding: const EdgeInsets.symmetric(
        vertical: AppDimens.appBarHeight,
      ),

      child: Container(
        width: 480, // Keeping width as is, focusing on height
        height: 440, // Reduced height from 500 to 400
        padding: const EdgeInsets.all(AppDimens.md),
        child: Column(
          spacing: AppDimens.md,
          children: [
            DialogHeader(title: "Reject Refund Request", showDivider: false),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  spacing: AppDimens.lg,
                  children: [
                    CustomInputBox(
                      controller: commentController,
                      labelText: "Reason for rejection",
                      hintText: "Write a reason",
                      maxLines: 5,
                      border: const BorderSide(
                        color: AppColors.cardBorder,
                        width: 1,
                      ),
                    ),
                    FileUploader(
                      pickedFiles: _pickedFiles,
                      onPick: _pickFiles,
                      onRemove: _removeFile,
                    ),
                  ],
                ),
              ),
            ),
            Row(
              spacing: AppDimens.xl,
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: "Cancel",
                    onPressed: () => context.pop(),
                    isOutlined: true,
                    textColor: AppColors.textSecondary,
                    borderSide: const BorderSide(
                      color: AppColors.cardBorder,
                      width: 1,
                    ),
                  ),
                ),
                Expanded(
                  child: PrimaryButton(
                    label: "Reject",
                    prefixIcon: Icons.close,
                    color: AppColors.error,
                    isLoading: state.isLoading || _isUploading,
                    onPressed: () async {
                      if (commentController.text.trim().isEmpty) return;

                      setState(() => _isUploading = true);
                      try {
                        List<String> attachmentUrls = [];

                        if (_pickedFiles.isNotEmpty) {
                          // Filter out files that failed to load bytes to prevent runtime errors
                          final validFiles = _pickedFiles
                              .where((f) => f.bytes != null)
                              .toList();

                          if (validFiles.length != _pickedFiles.length) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Some images could not be processed and were skipped.',
                                ),
                              ),
                            );
                          }

                          await ref
                              .read(storageViewmodelProvider.notifier)
                              .requestUploadUrls(
                                validFiles
                                    .map(
                                      (f) => UploadFileRequest(
                                        folder: StorageFolder.refundRequests,
                                        fileName: f.name,
                                        contentType:
                                            Validators.getImageContentType(
                                              f.name,
                                            ),
                                      ),
                                    )
                                    .toList(),
                              );

                          final uploadMeta =
                              ref
                                  .read(storageViewmodelProvider)
                                  .value
                                  ?.uploadUrls ??
                              [];

                          // 2. Perform PUT requests
                          final dio = Dio();
                          for (int i = 0; i < validFiles.length; i++) {
                            await dio.put(
                              uploadMeta[i].uploadUrl,
                              data: validFiles[i].bytes,
                              options: Options(
                                headers: {'x-ms-blob-type': 'BlockBlob'},
                              ),
                            );
                            attachmentUrls.add(uploadMeta[i].blobUrl);
                          }
                        }

                        // 3. Submit Rejection
                        await ref
                            .read(refundRequestViewModelProvider.notifier)
                            .rejectRefundRequest(
                              request: PatchRejectRefundRequestsRequest(
                                id: widget.refundID,
                                rejectionReason: commentController.text,
                                attachmentUrls: attachmentUrls,
                              ),
                            );

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Refund rejected successfully"),
                            backgroundColor: Colors.green,
                          ),
                        );

                        context.pop();
                      } on DioException catch (e) {
                        String message =
                            e.response?.data['message'] ??
                            "Something went wrong";
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(message),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      } finally {
                        if (mounted) setState(() => _isUploading = false);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class FileUploader extends StatelessWidget {
  final List<PlatformFile> pickedFiles;
  final VoidCallback onPick;
  final Function(int) onRemove;

  const FileUploader({
    super.key,
    required this.pickedFiles,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return LabelledWidget(
      label: "Upload evidence photos (optional)",
      child: Column(
        children: [
          GestureDetector(
            onTap: onPick,
            child: Container(
              width: double.infinity,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF979797).withValues(alpha: 0.1),
                border: Border.all(width: 1, color: AppColors.cardBorder),
                borderRadius: BorderRadius.circular(AppDimens.radiusLg),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.upload_file_outlined, size: 32),
                  const SizedBox(height: AppDimens.sm),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppDimens.fontSm,
                      ),
                      children: [
                        TextSpan(
                          text: "Drag your file(s) or ",
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                        TextSpan(
                          text: "browse",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.sm),
                  const Text(
                    "Max 10 MB files are allowed",
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppDimens.fontMd,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (pickedFiles.isNotEmpty) ...[
            const SizedBox(height: AppDimens.md),
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: pickedFiles.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppDimens.sm),
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.cardBorder),
                          image: pickedFiles[index].bytes != null
                              ? DecorationImage(
                                  image: MemoryImage(pickedFiles[index].bytes!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: pickedFiles[index].bytes == null
                            ? const Center(child: Icon(Icons.broken_image))
                            : null,
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => onRemove(index),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
