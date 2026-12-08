import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/category_model.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/model/ai_analysis_model.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/model/create_job_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/viewmodel/ai_analysis_provider.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/model/post_book_provider/post_book_provider_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/viewmodel/provider_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/ai_category_picker.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

// ─── Duration options ─────────────────────────────────────────────────────────
const _durationLabels = ['1 Month', '3 Months', '6 Months'];
const _durationValues = [1, 3, 6];

Future<bool?> showBookProviderDialog(
  BuildContext context, {
  required String providerId,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => BookProviderDialog(providerId: providerId),
  );
}

class BookProviderDialog extends ConsumerStatefulWidget {
  final String providerId;
  const BookProviderDialog({super.key, required this.providerId});

  @override
  ConsumerState<BookProviderDialog> createState() => _BookProviderDialogState();
}

class _BookProviderDialogState extends ConsumerState<BookProviderDialog> {
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  final _uploadHelper = FileUploadHelper();

  AiCategory? _selectedAiCategory;
  CategoryItemModel? _selectedBackendCategory;

  int _durationIndex = 0;

  final List<JobPhotoRequest> _photos = [];
  bool _isUploadingPhotos = false;
  bool _isBooking = false;

  @override
  void dispose() {
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _onDescriptionChanged(String text) {
    if (text.trim().isEmpty) {
      ref.read(aiAnalysisProvider.notifier).reset();
    }
  }

  void _onAiIconTap() {
    final text = _descController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a description first to get AI category suggestions.',
          ),
        ),
      );
      return;
    }
    ref.read(aiAnalysisProvider.notifier).analyze(text);
  }

  Future<void> _pickPhotos() async {
    setState(() => _isUploadingPhotos = true);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.image,
        withData: true,
        withReadStream: true,
        allowMultiple: true,
      );
      if (result == null || result.files.isEmpty) return;

      for (final file in result.files) {
        Uint8List? bytes = file.bytes;
        if (bytes == null && file.readStream != null) {
          final chunks = <int>[];
          await for (final chunk in file.readStream!) {
            chunks.addAll(chunk);
          }
          bytes = Uint8List.fromList(chunks);
        }
        if (bytes == null) continue;
        if (mounted) {
          setState(() {
            _photos.add(
              JobPhotoRequest(
                fileUrl: '',
                sortOrder: _photos.length,
                fileName: file.name,
                previewBytes: bytes!.toList(),
              ),
            );
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not load photo: $e')));
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhotos = false);
    }
  }

  String? get _resolvedCategoryId {
    if (_selectedAiCategory != null) return _selectedAiCategory!.id;
    if (_selectedBackendCategory != null)
      return _selectedBackendCategory!.value;
    final aiState = ref.read(aiAnalysisProvider);
    return aiState.selected?.id;
  }

  Future<void> _handleBook() async {
    final desc = _descController.text.trim();
    final location = _locationController.text.trim();
    final categoryId = _resolvedCategoryId;

    if (desc.isEmpty || location.isEmpty || categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in description, category and location.'),
        ),
      );
      return;
    }

    setState(() => _isBooking = true);
    try {
      final List<PostBookProviderPhoto> uploadedPhotos = [];
      if (_photos.isNotEmpty) {
        final rawFiles = _photos
            .where((p) => p.previewBytes != null)
            .map(
              (p) => (
                bytes: Uint8List.fromList(p.previewBytes!),
                fileName: p.fileName ?? 'photo.jpg',
              ),
            )
            .toList();

        if (rawFiles.isNotEmpty) {
          final urls = await _uploadHelper.uploadRawFiles(
            files: rawFiles,
            folder: StorageFolder.jobs,
          );
          for (int i = 0; i < urls.length; i++) {
            uploadedPhotos.add(
              PostBookProviderPhoto(fileUrl: urls[i].blobUrl, sortOrder: i),
            );
          }
        }
      }

      final request = PostBookProviderRequest(
        providerProfileId: widget.providerId,
        description: desc,
        categoryId: categoryId,
        locationText: location,
        engagement: 'single',
        durationMonths: _durationValues[_durationIndex],
        photos: uploadedPhotos,
      );

      final response = await ref
          .read(providerViewModelProvider.notifier)
          .submitBookProviderForm(request: request);

      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);
        context.pop(true);
        messenger.showSnackBar(
          SnackBar(
            content: Text(response.message),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to book provider: $e')));
      }
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  Widget _buildCancelButton(BuildContext context) {
    return PrimaryButton(
      label: 'Cancel',
      onPressed: _isBooking ? () {} : () => context.pop(),
      isOutlined: true,
      textColor: AppColors.textSecondary,
      borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
    );
  }

  Widget _buildBookButton() {
    return PrimaryButton(
      label: _isBooking ? 'Booking...' : 'Book',
      postIcon: _isBooking ? null : Icons.arrow_forward_ios,
      onPressed: _isBooking ? () {} : _handleBook,
    );
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(aiAnalysisProvider);
    final isMobile = LayoutUtils.isMobile(context);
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
          width: 480,
          padding: const EdgeInsets.all(AppDimens.md),
          child: Column(
            spacing: AppDimens.md,
            children: [
              DialogHeader(
                title: 'Book Provider',
                subtitle: 'Describe what you need done',
                showSubtitle: true,
                showDivider: true,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppDimens.lg,
                    children: [
                      // Description — triggers AI analysis
                      CustomInputBox(
                        controller: _descController,
                        isRequired: true,
                        labelText: 'Description',
                        hintText:
                            'Provide details about the task and any requirements ...',
                        maxLines: 5,
                        border: const BorderSide(
                          color: AppColors.cardBorder,
                          width: 1,
                        ),
                        onChanged: _onDescriptionChanged,
                        maxCharacters: 2000,
                      ),

                      // Category with AI suggestion
                      LabelledWidget(
                        label: 'Category',
                        isRequired: true,
                        child: Row(
                          children: [
                            AiSuggestionPicker(
                              isLoading:
                                  aiState.status == AiAnalysisStatus.loading,
                              hasResults: aiState.hasResults,
                              onTap: _onAiIconTap,
                              categories: aiState.categories,
                              selectedId:
                                  (_selectedAiCategory ?? aiState.selected)?.id,
                              onSelect: (cat) {
                                setState(() {
                                  _selectedAiCategory = cat;
                                  _selectedBackendCategory = null;
                                });
                                ref
                                    .read(aiAnalysisProvider.notifier)
                                    .selectCategory(cat);
                              },
                            ),
                            const SizedBox(width: AppDimens.sm),
                            Expanded(
                              child: AiCategorySelectorField(
                                aiSuggestions: aiState.categories,
                                selectedAi:
                                    _selectedAiCategory ?? aiState.selected,
                                selectedBackend: _selectedBackendCategory,
                                onAiSelected: (cat) => setState(() {
                                  _selectedAiCategory = cat;
                                  _selectedBackendCategory = null;
                                }),
                                onBackendSelected: (cat) => setState(() {
                                  _selectedBackendCategory = cat;
                                  _selectedAiCategory = null;
                                }),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Service Duration
                      LabelledWidget(
                        label: 'Service Duration',
                        isRequired: true,
                        child: _StyledDropdown(
                          value: _durationIndex,
                          labels: _durationLabels,
                          onChanged: (i) => setState(() => _durationIndex = i),
                        ),
                      ),

                      // Location
                      CustomInputBox(
                        controller: _locationController,
                        isRequired: true,
                        labelText: 'Location',
                        hintText: 'e.g. Surry Hills, NSW',
                        border: const BorderSide(
                          color: AppColors.cardBorder,
                          width: 1,
                        ),
                      ),

                      // Photos
                      LabelledWidget(
                        label: 'Photos',
                        child: _PhotoSection(
                          photos: _photos,
                          isUploading: _isUploadingPhotos,
                          onTap: _pickPhotos,
                          onRemove: (i) => setState(() => _photos.removeAt(i)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Flex(
                direction: isMobile ? Axis.vertical : Axis.horizontal,
                // Spacing works beautifully with both vertical and horizontal directions!
                spacing: isMobile ? AppDimens.md : AppDimens.xl,
                // Reverse the order on mobile if you want 'Book' on top of 'Cancel' (optional)
                verticalDirection: VerticalDirection.up,
                children: [
                  // Expanded is only valid inside a Flex/Row/Column.
                  // On mobile, if we switch to a vertical layout, we wrap in SizedBox
                  // instead of Expanded so the buttons don't try to stretch vertically.
                  isMobile
                      ? SizedBox(
                          width: double.infinity,
                          child: _buildCancelButton(context),
                        )
                      : Expanded(child: _buildCancelButton(context)),
                  isMobile
                      ? SizedBox(
                          width: double.infinity,
                          child: _buildBookButton(),
                        )
                      : Expanded(child: _buildBookButton()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Duration dropdown ────────────────────────────────────────────────────────
class _StyledDropdown extends StatelessWidget {
  final int value;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  const _StyledDropdown({
    required this.value,
    required this.labels,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimens.inputHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.smMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          isExpanded: true,
          dropdownColor: AppColors.surface,
          value: value,
          items: List.generate(
            labels.length,
            (i) => DropdownMenuItem<int>(
              value: i,
              child: Text(
                labels[i],
                style: const TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

// ─── Photo section ─────────────────────────────────────────────────────────────
class _PhotoSection extends StatelessWidget {
  final List<JobPhotoRequest> photos;
  final bool isUploading;
  final VoidCallback onTap;
  final ValueChanged<int> onRemove;

  const _PhotoSection({
    required this.photos,
    required this.isUploading,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: isUploading ? null : onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: AppDimens.xl),
            decoration: BoxDecoration(
              color: const Color(0xFF979797).withValues(alpha: 0.1),
              border: Border.all(width: 1, color: AppColors.cardBorder),
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            ),
            child: isUploading
                ? const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : Column(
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
                              text: 'Drag your file(s) or ',
                              style: TextStyle(color: AppColors.textPrimary),
                            ),
                            TextSpan(
                              text: 'browse',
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
                        'Max 10 MB files are allowed',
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
        if (photos.isNotEmpty) ...[
          const SizedBox(height: AppDimens.md),
          Wrap(
            spacing: AppDimens.sm,
            runSpacing: AppDimens.sm,
            children: List.generate(photos.length, (i) {
              final p = photos[i];
              const double size = 72.0;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    child: p.previewBytes != null
                        ? Image.memory(
                            Uint8List.fromList(p.previewBytes!),
                            width: size,
                            height: size,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: size,
                            height: size,
                            color: AppColors.cardBorder,
                            child: const Icon(
                              Icons.image,
                              color: AppColors.textHint,
                            ),
                          ),
                  ),
                  Positioned(
                    top: -6,
                    right: -6,
                    child: GestureDetector(
                      onTap: () => onRemove(i),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ],
    );
  }
}
