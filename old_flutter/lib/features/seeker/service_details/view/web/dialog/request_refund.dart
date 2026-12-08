import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_models.dart';
import 'package:service_marketplace_au_frontend/features/storage/viewmodel/storage_viewmodel.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_picker_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showRequestRefundDialog(
  BuildContext context, {
  required String jobId,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => RequestRefundDialog(jobId: jobId),
  );
}

class _RefundReasonItem {
  final String label;
  final String value;

  const _RefundReasonItem({required this.label, required this.value});
}

class RequestRefundDialog extends ConsumerStatefulWidget {
  final String jobId;
  const RequestRefundDialog({super.key, required this.jobId});

  @override
  ConsumerState<RequestRefundDialog> createState() =>
      _RequestRefundDialogState();
}

class _RequestRefundDialogState extends ConsumerState<RequestRefundDialog> {
  String? selectedReason = "poor_service_quality";
  late final TextEditingController commentController;
  final List<PlatformFile> _pickedFiles = [];
  bool _isUploadingFiles = false;

  static const List<_RefundReasonItem> _refundReasons = [
    _RefundReasonItem(
      label: "Poor service quality",
      value: "poor_service_quality",
    ),
    _RefundReasonItem(
      label: "Service not as described",
      value: "wrong_service_provided",
    ),
    _RefundReasonItem(label: "Work incomplete", value: "service_not_completed"),
    _RefundReasonItem(label: "Provider no show", value: "provider_no_show"),
    _RefundReasonItem(label: "Safety concern", value: "safety_concern"),
    _RefundReasonItem(label: "Other", value: "other"),
  ];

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
      // 10 MB in bytes = 10 * 1024 * 1024
      const int maxSizeBytes = 10 * 1024 * 1024;

      final validFiles = result
          .where((file) => file.size <= maxSizeBytes)
          .toList();
      final oversizedCount = result.length - validFiles.length;

      if (oversizedCount > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$oversizedCount file${oversizedCount > 1 ? "s were" : " was"} skipped because they exceeded the 10 MB limit.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }

      if (validFiles.isNotEmpty) {
        setState(() => _pickedFiles.addAll(validFiles));
      }
    }
  }

  void _removeFile(int index) {
    setState(() => _pickedFiles.removeAt(index));
  }

  Future<void> _submitRequest() async {
    if (selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a reason for refund.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a comment for your request.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isUploadingFiles = true);
    List<String> attachmentUrls = [];
    try {
      if (_pickedFiles.isNotEmpty) {
        final validFiles = _pickedFiles.where((f) => f.bytes != null).toList();

        if (validFiles.length != _pickedFiles.length) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Some images could not be processed and were skipped.',
              ),
            ),
          );
        }

        final dio = Dio();

        // ─── Loop through files one by one ──────────────────────────────
        for (final file in validFiles) {
          // Safe MIME type extraction
          final segments = file.name.split('.');
          final ext = segments.length > 1
              ? segments.last.toLowerCase().trim()
              : '';

          String contentType;
          switch (ext) {
            case 'png':
              contentType = 'image/png';
              break;
            case 'jpg':
            case 'jpeg':
              contentType = 'image/jpeg';
              break;
            case 'gif':
              contentType = 'image/gif';
              break;
            case 'webp':
              contentType = 'image/webp';
              break;
            default:
              contentType = 'image/jpeg'; // Safe fallback
          }

          // 1. Request a single upload URL
          await ref.read(storageViewmodelProvider.notifier).requestUploadUrls([
            UploadFileRequest(
              folder: StorageFolder.refundRequests,
              fileName: file.name,
              contentType: contentType,
            ),
          ]);

          // 2. Safely read the generated URL
          final storageState = ref.read(storageViewmodelProvider);
          final urls = storageState.value?.uploadUrls ?? [];

          if (urls.isEmpty) {
            throw Exception("Failed to generate upload URL for ${file.name}");
          }

          final targetMeta = urls.first;

          // 3. Upload bytes directly to Azure
          await dio.put(
            targetMeta.uploadUrl,
            data: file.bytes,
            options: Options(
              headers: {
                'x-ms-blob-type': 'BlockBlob',
                'Content-Type': contentType,
              },
            ),
          );

          // 4. Save the blob URL
          attachmentUrls.add(targetMeta.blobUrl);
        }
      }

      // Submit Refund Request with all accumulated attachment URLs
      await ref
          .read(serviceDetailViewModelProvider.notifier)
          .onSubmitRefundRequest(
            serviceId: widget.jobId,
            reason: selectedReason!,
            comments: commentController.text,
            evidenceUrls: attachmentUrls,
          );
    } on DioException catch (e) {
      if (!mounted) return;

      final String message =
          e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      if (mounted) context.pop();
    } finally {
      if (mounted) {
        setState(() => _isUploadingFiles = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(serviceDetailViewModelProvider);

    ref.listen<AsyncValue<void>>(serviceDetailViewModelProvider, (
      previous,
      next,
    ) {
      next.whenOrNull(
        data: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Refund request has been sent successfully"),
              backgroundColor: Colors.green,
            ),
          );
          if (mounted) context.pop(true);
        },
        error: (error, _) {
          String errorMessage = 'An error occurred.';
          if (error is DioException) {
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.redAccent,
            ),
          );
          if (mounted) context.pop(true);
        },
      );
    });

    return Dialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppDimens.mdLg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 400,
          maxWidth: 512,
          minHeight: 500,
          maxHeight: 720,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppDimens.md),
          child: Column(
            spacing: AppDimens.md,
            children: [
              DialogHeader(
                title: "Request a Refund",
                subtitle:
                    "Please provide the reason for the refund request so we can assist you better.",
                showSubtitle: true,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    spacing: AppDimens.lg,
                    children: [
                      CustomComboBox(
                        labelText: "Reason for refund request",
                        hintText: "Pick a reason",
                        onChanged: (value) {
                          setState(() {
                            selectedReason = _refundReasons[value].value;
                          });
                        },
                        items: List.generate(
                          _refundReasons.length,
                          (index) => DropdownMenuItem<String>(
                            value: index.toString(),
                            child: Text(_refundReasons[index].label),
                          ),
                        ),
                      ),
                      CustomInputBox(
                        controller: commentController,
                        isRequired: true,
                        labelText: "Comment",
                        hintText: "Explain the issue in detail...",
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
              _Actions(
                onSubmit: _submitRequest,
                isLoading: state.isLoading || _isUploadingFiles,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  final VoidCallback onSubmit;
  final bool isLoading;

  const _Actions({required this.onSubmit, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobile(context);

    final cancelButton = PrimaryButton(
      label: "Cancel",
      onPressed: () => context.pop(),
      isOutlined: true,
      textColor: AppColors.textSecondary,
      borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
    );

    final submitButton = PrimaryButton(
      label: "Submit Request",
      postIcon: Icons.arrow_forward_ios,
      isLoading: isLoading,
      onPressed: onSubmit,
    );

    return Flex(
      direction: isMobile ? Axis.vertical : Axis.horizontal,
      spacing: AppDimens.mdLg,
      crossAxisAlignment: isMobile
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        isMobile ? cancelButton : Expanded(child: cancelButton),
        isMobile ? submitButton : Expanded(child: submitButton),
      ],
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
          _buildPhotoPreview(context),
        ],
      ),
    );
  }

  Widget _buildPhotoPreview(BuildContext context) {
    if (pickedFiles.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppDimens.md),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: pickedFiles.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppDimens.sm),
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
    );
  }
}
