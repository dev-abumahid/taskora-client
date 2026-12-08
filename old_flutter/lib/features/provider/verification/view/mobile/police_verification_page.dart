import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/title_case.dart';
import 'package:service_marketplace_au_frontend/core/utils/extensions.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/model/verification_case.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/viewmodel/verification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/file_type_selection_dialog.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/file_upload_area.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/verification_status_notice.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class PoliceVerificationPage extends ConsumerStatefulWidget {
  const PoliceVerificationPage({super.key});

  @override
  ConsumerState<PoliceVerificationPage> createState() =>
      _PoliceVerificationPageState();
}

class _PoliceVerificationPageState
    extends ConsumerState<PoliceVerificationPage> {
  final _policeRefController = TextEditingController();
  final _pickedFile = ValueNotifier<PlatformFile?>(null);
  final _isSubmitting = ValueNotifier<bool>(false);
  final _isLoading = ValueNotifier<bool>(true);
  VerificationCase? _case;

  @override
  void initState() {
    super.initState();
    _loadCase();
  }

  Future<void> _loadCase() async {
    _isLoading.value = true;
    final result = await ref
        .read(verificationViewModelProvider.notifier)
        .getCase();
    if (mounted) {
      _case = result;
      _isLoading.value = false;
    }
  }

  Future<void> _pickFile() async {
    final List<PlatformFile>? files = await showFileTypePickerDialog(
      context,
      isMultipleFile: false,
    );

    if (files == null || files.isEmpty || !mounted) return;
    _pickedFile.value = files.first;
  }

  Future<void> _submit() async {
    final step = _case?.stepOf('POLICE_CHECK');
    final hasExistingFile = step?.file?.fileUrl != null;

    if (_pickedFile.value == null && !hasExistingFile) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload your National Crime Check document'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_policeRefController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your Police Check Reference No.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _isSubmitting.value = true;
    try {
      String? fileUrl;
      if (_pickedFile.value != null && _pickedFile.value!.bytes != null) {
        final uploaded = await FileUploadHelper().uploadRawFiles(
          files: [
            (
              bytes: _pickedFile.value!.bytes!,
              fileName: _pickedFile.value!.name,
            ),
          ],
          folder: StorageFolder.verification,
        );
        if (!mounted) return;
        if (uploaded.isNotEmpty) fileUrl = uploaded.first.blobUrl;
      }

      final result = await ref
          .read(verificationViewModelProvider.notifier)
          .submitPoliceCheck(
            policeRefNo: _policeRefController.text.trim(),
            fileUrl: fileUrl,
          );

      if (mounted) {
        if (result.hasError) {
          String errorMessage = 'An unexpected error occurred';

          if (result.error is DioException) {
            final dioError = result.error as DioException;
            errorMessage =
                dioError.response?.data?['message']?.toString() ??
                dioError.message ??
                errorMessage;
          } else {
            errorMessage = result.error.toString();
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Police check submitted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          _loadCase();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      _isSubmitting.value = false;
    }
  }

  @override
  void dispose() {
    _pickedFile.dispose();
    _isSubmitting.dispose();
    _isLoading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SecondaryAppBar(title: 'Verification'),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.screenHPadding,
            vertical: AppDimens.lg,
          ),
          child: ValueListenableBuilder<bool>(
            valueListenable: _isLoading,
            builder: (context, isLoading, child) {
              if (isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final step = _case?.stepOf('POLICE_CHECK');
              final isSubmitted = step?.isSubmitted ?? false;
              final stepStatus = step?.status ?? 'pending';
              _policeRefController.text = step?.policeRefNo ?? "";

              String effectiveStatus;
              String title;
              String message;

              if (stepStatus == 'rejected') {
                effectiveStatus = 'rejected';
                title = 'Police Check Failed';
                final reason = step?.rejectionReason;
                final note = step?.rejectionNote;

                message =
                    (reason != null && reason.isNotEmpty) ||
                        (note != null && note.isNotEmpty)
                    ? '${reason != null && reason.isNotEmpty ? '(${reason.toTitleCaseFromSnake}) ' : ''}${note ?? ''}'
                          .trim()
                    : 'We couldn\'t verify your Police Check. Please review the document and try again.';
              } else if (stepStatus == 'approved') {
                effectiveStatus = 'approved';
                title = 'Police Check Verified';
                message = 'Your Police Check has been successfully verified.';
              } else if (stepStatus == "submitted") {
                effectiveStatus = 'submitted';
                title = 'Police Check Under Review';
                message =
                    'Your Police Check document is currently being reviewed.';
              } else {
                effectiveStatus = 'pending';
                title = 'Police Check Verification';
                message =
                    'Please upload a valid National Crime Check document to proceed.';
              }

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VerificationStatusNotice(
                      title: title,
                      message: message,
                      status: effectiveStatus,
                    ),
                    const SizedBox(height: AppDimens.sm),
                    const Text(
                      'Step 5 : Police check',
                      style: TextStyle(
                        fontSize: AppDimens.fontXl2,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.md),
                    PrimaryTextFormField(
                      controller: _policeRefController,
                      label: 'Police Check Reference No.',
                      hint: 'e.g. NCC-REF-2025-0001',
                      enable: !isSubmitted,
                      isRequired: true,
                    ),
                    const SizedBox(height: AppDimens.md),
                    const Text(
                      'Upload a National Crime Check',
                      style: TextStyle(
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.sm),
                    ValueListenableBuilder<PlatformFile?>(
                      valueListenable: _pickedFile,
                      builder: (context, file, _) {
                        final displayFileName =
                            file?.name ??
                            (step?.file?.fileUrl != null
                                ? 'Uploaded Document'
                                : null);
                        return FileUploadArea(
                          fileName: displayFileName,
                          onTap: isSubmitted ? null : _pickFile,
                        );
                      },
                    ),
                    const SizedBox(height: AppDimens.xl2),

                    if (!isSubmitted)
                      ValueListenableBuilder<bool>(
                        valueListenable: _isSubmitting,
                        builder: (context, submitting, _) {
                          return PrimaryButton(
                            label: 'Submit',
                            isLoading: submitting,
                            onPressed: _submit,
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
