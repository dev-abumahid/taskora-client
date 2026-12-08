import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_picker_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_models.dart';
import 'package:service_marketplace_au_frontend/features/storage/viewmodel/storage_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

import '../../../../service/create_service/view/mobile/create_service_screen.dart';

class RefundRequestScreen extends ConsumerStatefulWidget {
  const RefundRequestScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  ConsumerState<RefundRequestScreen> createState() =>
      _RequestRefundDialogState();
}

class _RequestRefundDialogState extends ConsumerState<RefundRequestScreen> {
  String? selectedReason;
  final _commentCtrl = TextEditingController();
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

  Future<void> _pickFiles() async {
    final result = await FilePickerUtils.pickMultipleFiles(
      type: FileType.image,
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

    if (_commentCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please explain in the comment.'),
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

        await ref
            .read(storageViewmodelProvider.notifier)
            .requestUploadUrls(
              validFiles
                  .map(
                    (f) => UploadFileRequest(
                      folder: StorageFolder.refundRequests,
                      fileName: f.name,
                      contentType: 'image/*',
                    ),
                  )
                  .toList(),
            );

        final uploadMeta =
            ref.read(storageViewmodelProvider).value?.uploadUrls ?? [];

        final dio = Dio();
        for (int i = 0; i < validFiles.length; i++) {
          await dio.put(
            uploadMeta[i].uploadUrl,
            data: validFiles[i].bytes,
            options: Options(headers: {'x-ms-blob-type': 'BlockBlob'}),
          );
          attachmentUrls.add(uploadMeta[i].blobUrl);
        }
      }

      await ref
          .read(serviceDetailViewModelProvider.notifier)
          .onSubmitRefundRequest(
            serviceId: widget.serviceId,
            reason: selectedReason!,
            comments: _commentCtrl.text,
            evidenceUrls: attachmentUrls,
          );
    } catch (e) {
      if (mounted) {
        if (e is DioException && e.response?.statusCode == 400) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isUploadingFiles = false);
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
          if (mounted) context.pop(true);
        },
        error: (error, _) {
          String errorMessage = 'An error occurred.';
          if (error is DioException && error.response?.statusCode == 400) {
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
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(errorMessage)));
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Request a Refund'),
        leading: InkWell(
          child: Icon(Icons.arrow_back_ios_new_rounded),
          onTap: () => context.pop(false),
        ),
      ),

      backgroundColor: AppColors.background,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppDimens.md),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                'Please provide the reason for the refund request so we can assist you better.',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),

              SizedBox(height: 16),

              FieldLabel(label: 'Reason for refund request', isRequired: true),
              const SizedBox(height: AppDimens.smMd),
              SizedBox(
                height: 50,

                child: CustomComboBox(
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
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
              ),

              SizedBox(height: 16),

              FieldLabel(label: 'Additional comments', isRequired: true),
              const SizedBox(height: AppDimens.smMd),
              CustomInputBox(
                controller: _commentCtrl,
                hintText: 'Explain the issue in detail...',
                maxLines: 5,
                border: const BorderSide(color: AppColors.cardBorder, width: 1),
              ),

              SizedBox(height: 16),

              FileUploader(
                pickedFiles: _pickedFiles,
                onPick: _pickFiles,
                onRemove: _removeFile,
              ),

              SizedBox(height: 16),

              PrimaryButton(
                label: "Submit Request",
                postIcon: Icons.arrow_forward_ios,
                isLoading: state.isLoading || _isUploadingFiles,
                onPressed: _submitRequest,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FileUploader extends StatelessWidget {
  const FileUploader({
    super.key,
    required this.pickedFiles,
    required this.onPick,
    required this.onRemove,
  });

  final List<PlatformFile> pickedFiles;
  final VoidCallback onPick;
  final Function(int) onRemove;

  @override
  Widget build(BuildContext context) {
    return LabelledWidget(
      child: Column(
        crossAxisAlignment: .start,
        children: [
          FieldLabel(
            label: 'Upload evidence photos (optional)',
            isRequired: false,
          ),

          const SizedBox(height: AppDimens.smMd),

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

class _RefundReasonItem {
  final String label;
  final String value;

  const _RefundReasonItem({required this.label, required this.value});
}
