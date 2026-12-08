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
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/file_type_selection_dialog.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/file_upload_area.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/verification_status_notice.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class WorkVerificationPage extends ConsumerStatefulWidget {
  const WorkVerificationPage({super.key});

  @override
  ConsumerState<WorkVerificationPage> createState() =>
      _WorkVerificationPageState();
}

class _WorkVerificationPageState extends ConsumerState<WorkVerificationPage> {
  final _status = ValueNotifier<String?>(null); // 'CITIZEN_PR' | 'VISA'
  final _citizenDocumentType = ValueNotifier<String?>(null);
  final _pickedFile = ValueNotifier<PlatformFile?>(null);
  final _passportFile = ValueNotifier<PlatformFile?>(null);
  final _vevoFile = ValueNotifier<PlatformFile?>(null);

  final _isSubmitting = ValueNotifier<bool>(false);
  final _isLoading = ValueNotifier<bool>(true);
  VerificationCase? _case;

  @override
  void initState() {
    super.initState();
    _loadCase();
  }

  @override
  void dispose() {
    _status.dispose();
    _citizenDocumentType.dispose();
    _pickedFile.dispose();
    _passportFile.dispose();
    _vevoFile.dispose();
    _isSubmitting.dispose();
    _isLoading.dispose();
    super.dispose();
  }

  Future<void> _loadCase() async {
    _isLoading.value = true;
    final result = await ref
        .read(verificationViewModelProvider.notifier)
        .getCase();
    if (mounted) {
      _case = result;
      final step = _case?.stepOf('RIGHT_TO_WORK');
      if (step != null) {
        _status.value = step.rightToWorkStatus;
        _citizenDocumentType.value = step.citizenDocumentType;
      }
      _isLoading.value = false;
    }
  }

  Future<void> _pickFile(ValueNotifier<PlatformFile?> notifier) async {
    final List<PlatformFile>? files = await showFileTypePickerDialog(
      context,
      isMultipleFile: false,
    );

    if (files == null || files.isEmpty || !mounted) return;
    notifier.value = files.first;
  }

  Future<String?> _uploadFile(PlatformFile? file) async {
    if (file != null && file.bytes != null) {
      final uploaded = await FileUploadHelper().uploadRawFiles(
        files: [(bytes: file.bytes!, fileName: file.name)],
        folder: StorageFolder.verification,
      );
      if (uploaded.isNotEmpty) return uploaded.first.blobUrl;
    }
    return null;
  }

  Future<void> _submit() async {
    if (_status.value == null) {
      _showError('Please select your citizenship status');
      return;
    }

    if (_status.value == 'CITIZEN_PR') {
      if (_citizenDocumentType.value == null) {
        _showError('Please select which document you want to submit');
        return;
      }
      if (_pickedFile.value == null &&
          _case?.stepOf('RIGHT_TO_WORK')?.file?.fileUrl == null) {
        _showError('Please upload a document');
        return;
      }
    } else if (_status.value == 'VISA') {
      if (_passportFile.value == null &&
          _case?.stepOf('RIGHT_TO_WORK')?.file?.passportFileUrl == null) {
        _showError('Please upload your overseas passport');
        return;
      }
      if (_vevoFile.value == null &&
          _case?.stepOf('RIGHT_TO_WORK')?.file?.vevoFileUrl == null) {
        _showError('Please upload your VEVO check document');
        return;
      }
    }

    _isSubmitting.value = true;
    try {
      String? fileUrl;
      String? passportFileUrl;
      String? vevoFileUrl;

      if (_status.value == 'CITIZEN_PR') {
        fileUrl = await _uploadFile(_pickedFile.value);
      } else {
        passportFileUrl = await _uploadFile(_passportFile.value);
        vevoFileUrl = await _uploadFile(_vevoFile.value);
      }

      if (!mounted) return;

      final result = await ref
          .read(verificationViewModelProvider.notifier)
          .submitRightToWork(
            rightToWorkStatus: _status.value!,
            citizenDocumentType: _status.value == 'CITIZEN_PR'
                ? _citizenDocumentType.value
                : null,
            fileUrl: fileUrl,
            passportFileUrl: passportFileUrl,
            vevoFileUrl: vevoFileUrl,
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
              content: Text('Work verification details submitted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          _loadCase();
        }
      }
    } catch (e) {
      if (mounted) _showError('Error: $e');
    } finally {
      _isSubmitting.value = false;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SecondaryAppBar(title: 'Verification'),
      body: SafeArea(
        child: ValueListenableBuilder<bool>(
          valueListenable: _isLoading,
          builder: (context, isLoading, child) {
            if (isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final step = _case?.stepOf('RIGHT_TO_WORK');
            final isSubmitted = step?.isSubmitted ?? false;
            final overallStatus = _case?.status ?? 'pending';
            final stepStatus = step?.status ?? 'pending';

            String effectiveStatus;
            String noticeTitle;
            String noticeMessage;

            if (stepStatus == 'rejected') {
              effectiveStatus = 'rejected';
              noticeTitle = 'Verification Rejected';
              final reason = step?.rejectionReason;
              final note = step?.rejectionNote;

              noticeMessage =
                  (reason != null && reason.isNotEmpty) ||
                      (note != null && note.isNotEmpty)
                  ? '${reason != null && reason.isNotEmpty ? '(${reason.toTitleCaseFromSnake}) ' : ''}${note ?? ''}'
                        .trim()
                  : 'Right to Work verification failed. Please check details.';
            } else if (stepStatus == 'approved') {
              effectiveStatus = 'approved';
              noticeTitle = 'Verification Approved';
              noticeMessage = 'Your Right to Work has been verified.';
            } else if (isSubmitted) {
              effectiveStatus = 'submitted';
              noticeTitle = 'Verification Under Review';
              noticeMessage =
                  'Your Right to Work documents are currently being reviewed.';
            } else {
              effectiveStatus = 'pending';
              noticeTitle = 'Verification Pending';
              noticeMessage = 'Verification is pending until approved.';
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimens.screenHPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VerificationStatusNotice(
                    title: noticeTitle,
                    message: noticeMessage,
                    status: effectiveStatus,
                  ),
                  const SizedBox(height: AppDimens.sm),
                  const Text(
                    'Step 4 : Right to Work Check',
                    style: TextStyle(
                      fontSize: AppDimens.fontXl,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.md),
                  const Text(
                    'To work as a Provider, you must:',
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(
                      left: AppDimens.md,
                      top: AppDimens.xs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '• Be at least 18 years old',
                          style: TextStyle(fontSize: AppDimens.fontMd),
                        ),
                        Text(
                          '• Provide valid identification',
                          style: TextStyle(fontSize: AppDimens.fontMd),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.lg),
                  const Text(
                    'Are you an Australian Citizen or Permanent Resident?',
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.sm),
                  ValueListenableBuilder<String?>(
                    valueListenable: _status,
                    builder: (context, statusValue, _) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _RadioOption(
                            label: 'Yes',
                            value: 'CITIZEN_PR',
                            groupValue: statusValue,
                            onChanged: isSubmitted
                                ? null
                                : (v) => _status.value = v,
                          ),
                          _RadioOption(
                            label: 'No (I am on a visa)',
                            value: 'VISA',
                            groupValue: statusValue,
                            onChanged: isSubmitted
                                ? null
                                : (v) => _status.value = v,
                          ),

                          if (statusValue == 'CITIZEN_PR') ...[
                            const SizedBox(height: AppDimens.md),
                            const Text(
                              'Select which document you want to submit',
                              style: TextStyle(
                                fontSize: AppDimens.fontMd,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppDimens.sm),
                            ValueListenableBuilder<String?>(
                              valueListenable: _citizenDocumentType,
                              builder: (context, docTypeValue, _) {
                                return Column(
                                  children: [
                                    _RadioOption(
                                      label:
                                          'Australian or New Zealand Passport',
                                      value: 'AU_NZ_PASSPORT',
                                      groupValue: docTypeValue,
                                      onChanged: isSubmitted
                                          ? null
                                          : (v) =>
                                                _citizenDocumentType.value = v,
                                    ),
                                    _RadioOption(
                                      label:
                                          'Australian Birth Certificate accompanied by a valid photo ID',
                                      value: 'BIRTH_CERTIFICATE',
                                      groupValue: docTypeValue,
                                      onChanged: isSubmitted
                                          ? null
                                          : (v) =>
                                                _citizenDocumentType.value = v,
                                    ),
                                    _RadioOption(
                                      label:
                                          'Australian Citizenship Certificate',
                                      value: 'CITIZENSHIP_CERTIFICATE',
                                      groupValue: docTypeValue,
                                      onChanged: isSubmitted
                                          ? null
                                          : (v) =>
                                                _citizenDocumentType.value = v,
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: AppDimens.md),
                            const Text(
                              'Upload document',
                              style: TextStyle(
                                fontSize: AppDimens.fontMd,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppDimens.sm),
                            ValueListenableBuilder<PlatformFile?>(
                              valueListenable: _pickedFile,
                              builder: (context, file, _) {
                                return FileUploadArea(
                                  fileName:
                                      file?.name ??
                                      (step?.file?.fileUrl != null
                                          ? 'Uploaded Document'
                                          : null),
                                  onTap: isSubmitted
                                      ? null
                                      : () => _pickFile(_pickedFile),
                                );
                              },
                            ),
                          ],

                          if (statusValue == 'VISA') ...[
                            const SizedBox(height: AppDimens.md),
                            const Text(
                              'Upload Your Overseas Passport',
                              style: TextStyle(
                                fontSize: AppDimens.fontMd,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppDimens.sm),
                            ValueListenableBuilder<PlatformFile?>(
                              valueListenable: _passportFile,
                              builder: (context, file, _) {
                                return FileUploadArea(
                                  fileName:
                                      file?.name ??
                                      (step?.file?.passportFileUrl != null
                                          ? 'Uploaded Passport'
                                          : null),
                                  onTap: isSubmitted
                                      ? null
                                      : () => _pickFile(_passportFile),
                                );
                              },
                            ),
                            const SizedBox(height: AppDimens.lg),
                            const Text(
                              'VEVO Entitlement Check',
                              style: TextStyle(
                                fontSize: AppDimens.fontMd,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppDimens.sm),
                            ValueListenableBuilder<PlatformFile?>(
                              valueListenable: _vevoFile,
                              builder: (context, file, _) {
                                return FileUploadArea(
                                  fileName:
                                      file?.name ??
                                      (step?.file?.vevoFileUrl != null
                                          ? 'Uploaded VEVO Check'
                                          : null),
                                  onTap: isSubmitted
                                      ? null
                                      : () => _pickFile(_vevoFile),
                                );
                              },
                            ),
                          ],
                        ],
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
    );
  }
}

class _RadioOption extends StatelessWidget {
  final String label;
  final String value;
  final String? groupValue;
  final ValueChanged<String?>? onChanged;

  const _RadioOption({
    required this.label,
    required this.value,
    required this.groupValue,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onChanged != null ? () => onChanged!(value) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Radio<String>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: AppColors.primary,
              visualDensity: VisualDensity.compact,
            ),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: (onChanged == null && groupValue != value)
                      ? AppColors.textHint
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
