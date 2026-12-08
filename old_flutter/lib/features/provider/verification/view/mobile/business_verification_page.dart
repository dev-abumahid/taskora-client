import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/title_case.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/model/verification_case.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/viewmodel/verification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service/create_service/view/mobile/create_service_screen.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/file_type_selection_dialog.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/file_upload_area.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/verification_status_notice.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class BusinessVerificationPage extends ConsumerStatefulWidget {
  const BusinessVerificationPage({super.key});

  @override
  ConsumerState<BusinessVerificationPage> createState() =>
      _BusinessVerificationPageState();
}

class _BusinessVerificationPageState
    extends ConsumerState<BusinessVerificationPage> {
  final _abnController = TextEditingController();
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
      final step = _case?.stepOf('BUSINESS');
      if (step?.abn != null) {
        _abnController.text = step!.abn!;
      }
      _isLoading.value = false;
    }
  }

  Future<void> _pickFile() async {
    final List<PlatformFile>? files = await showFileTypePickerDialog(
      context,
      isMultipleFile: false,
    );

    if (files != null && files.isNotEmpty && mounted) {
      _pickedFile.value = files.first;
    }
  }

  Future<void> _submit() async {
    final abn = _abnController.text.trim();
    if (abn.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your ABN'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_pickedFile.value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must upload your ABN Document'),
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
          .submitBusiness(abn: abn, fileUrl: fileUrl);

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
              content: Text('Business details submitted successfully'),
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
    _abnController.dispose();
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

              final step = _case?.stepOf('BUSINESS');
              final isSubmitted = step?.isSubmitted ?? false;
              final overallStatus = _case?.status ?? 'pending';
              final stepStatus = step?.status ?? 'pending';

              String effectiveStatus;
              String title;
              String message;

              if (stepStatus == 'rejected') {
                effectiveStatus = 'rejected';
                title = 'Business Verification Failed';
                final reason = step?.rejectionReason;
                final note = step?.rejectionNote;

                message =
                    (reason != null && reason.isNotEmpty) ||
                        (note != null && note.isNotEmpty)
                    ? '${reason != null && reason.isNotEmpty ? '(${reason.toTitleCaseFromSnake}) ' : ''}${note ?? ''}'
                          .trim()
                    : 'We couldn\'t verify your Business details. Please review the details and try again.';
              } else if (stepStatus == 'approved') {
                effectiveStatus = 'approved';
                title = 'Business Verified';
                message =
                    'Your Business details have been successfully verified.';
              } else if (stepStatus == "submitted") {
                effectiveStatus = 'submitted';
                title = 'Business Details Under Review';
                message =
                    'Your Business details are currently being reviewed. This usually takes 24-48 hours.';
              } else {
                effectiveStatus = 'pending';
                title = 'Business Verification';
                message =
                    'Verification is pending until approved. You need to upload both ABN and Australian registration document to get your business approved.';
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
                      'Step 1 : Business Details',
                      style: TextStyle(
                        fontSize: AppDimens.fontXl2,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.md),
                    PrimaryTextFormField(
                      controller: _abnController,
                      enable: !isSubmitted,
                      isRequired: true,
                      label: 'Australian Business Registration No',
                      hint: 'enter 9 digit business registration no',
                      labelStyle: const TextStyle(
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.lg),
                    FieldLabel(
                      label: 'Upload Australian registration document',
                      isRequired: true,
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
