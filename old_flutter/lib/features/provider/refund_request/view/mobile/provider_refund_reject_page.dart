import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mime/mime.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_picker_utils.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/model/patch_reject_refund_requests/patch_reject_refund_requests_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/viewmodel/refund_request_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_models.dart';
import 'package:service_marketplace_au_frontend/features/storage/viewmodel/storage_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/file_upload_area.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class ProviderRefundRejectPage extends ConsumerStatefulWidget {
  final String refundId;
  const ProviderRefundRejectPage({super.key, required this.refundId});

  @override
  ConsumerState<ProviderRefundRejectPage> createState() =>
      _ProviderRefundRejectPageState();
}

class _ProviderRefundRejectPageState
    extends ConsumerState<ProviderRefundRejectPage> {
  late final TextEditingController _reasonController;
  final ValueNotifier<List<PlatformFile>> _pickedFilesNotifier = ValueNotifier(
    [],
  );
  final ValueNotifier<bool> _isUploadingNotifier = ValueNotifier(false);

  Future<void> _pickFiles() async {
    final result = await FilePickerUtils.pickMultipleFiles(
      type: FileType.image,
    );
    if (result != null) {
      _pickedFilesNotifier.value = [..._pickedFilesNotifier.value, ...result];
    }
  }

  void _removeFile(int index) {
    final currentFiles = List<PlatformFile>.from(_pickedFilesNotifier.value);
    currentFiles.removeAt(index);
    _pickedFilesNotifier.value = currentFiles;
  }

  Future<void> _handleReject() async {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a reason for rejection')),
      );
      return;
    }

    _isUploadingNotifier.value = true;
    final messenger = ScaffoldMessenger.of(context);

    try {
      List<String> attachmentUrls = [];
      final pickedFiles = _pickedFilesNotifier.value;

      if (pickedFiles.isNotEmpty) {
        // Filter out files that failed to load bytes
        final validFiles = pickedFiles.where((f) => f.bytes != null).toList();

        if (validFiles.isNotEmpty) {
          // 1. Get SAS Upload URLs
          await ref
              .read(storageViewmodelProvider.notifier)
              .requestUploadUrls(
                validFiles
                    .map(
                      (f) => UploadFileRequest(
                        folder: StorageFolder.refundRequests,
                        fileName: f.name,
                        contentType: lookupMimeType(f.name) ?? 'image/*',
                      ),
                    )
                    .toList(),
              );

          final uploadMeta =
              ref.read(storageViewmodelProvider).value?.uploadUrls ?? [];

          // 2. Perform PUT requests
          final dio = Dio();
          for (int i = 0; i < validFiles.length; i++) {
            await dio.put(
              uploadMeta[i].uploadUrl,
              data: validFiles[i].bytes,
              options: Options(
                contentType:
                    lookupMimeType(validFiles[i].name) ??
                    'application/octet-stream',
                headers: {'x-ms-blob-type': 'BlockBlob'},
              ),
            );
            attachmentUrls.add(uploadMeta[i].blobUrl);
          }
        }
      }

      // 3. Submit Rejection
      await ref
          .read(refundRequestViewModelProvider.notifier)
          .rejectRefundRequest(
            request: PatchRejectRefundRequestsRequest(
              id: widget.refundId,
              rejectionReason: reason,
              attachmentUrls: attachmentUrls,
            ),
          );

      messenger.showSnackBar(
        const SnackBar(content: Text('Refund request rejected successfully')),
      );
      if (mounted) context.pop(true);
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) _isUploadingNotifier.value = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _reasonController = TextEditingController();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _pickedFilesNotifier.dispose();
    _isUploadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(refundRequestViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SecondaryAppBar(title: "Reject Refund Request"),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.all(AppDimens.md),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Reason for rejection",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimens.sm),
                TextField(
                  controller: _reasonController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: "Write a reason...",
                    hintStyle: const TextStyle(color: AppColors.textHint),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.lg),
                const Text(
                  "Upload evidence photos (optional)",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimens.sm),
                FileUploadArea(onTap: _pickFiles),
                ValueListenableBuilder<List<PlatformFile>>(
                  valueListenable: _pickedFilesNotifier,
                  builder: (context, pickedFiles, child) {
                    if (pickedFiles.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppDimens.md),
                        _buildPickedFilesList(pickedFiles),
                      ],
                    );
                  },
                ),

                const SizedBox(height: AppDimens.lg),
                const SizedBox(height: AppDimens.lg),

                ValueListenableBuilder<bool>(
                  valueListenable: _isUploadingNotifier,
                  builder: (context, isUploading, child) {
                    return PrimaryButton(
                      label: "Reject",
                      color: AppColors.error,
                      isLoading: state.isLoading || isUploading,
                      onPressed: _handleReject,
                      width: double.infinity,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPickedFilesList(List<PlatformFile> pickedFiles) {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: pickedFiles.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppDimens.sm),
        itemBuilder: (context, index) {
          final file = pickedFiles[index];
          return Stack(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.cardBorder),
                  image: file.bytes != null
                      ? DecorationImage(
                          image: MemoryImage(file.bytes!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: file.bytes == null
                    ? const Center(child: Icon(Icons.image))
                    : null,
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () => _removeFile(index),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
