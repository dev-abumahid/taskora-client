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
import 'package:service_marketplace_au_frontend/features/provider/verification/view/widget/identity_notice.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/viewmodel/verification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/file_type_selection_dialog.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/file_upload_area.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/verification_status_notice.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class IdentityVerificationPage extends ConsumerStatefulWidget {
  const IdentityVerificationPage({super.key});

  @override
  ConsumerState<IdentityVerificationPage> createState() =>
      _IdentityVerificationPageState();
}

class _IdentityVerificationPageState
    extends ConsumerState<IdentityVerificationPage> {
  final _identityType = ValueNotifier<String?>('PASSPORT');
  final _frontFile = ValueNotifier<PlatformFile?>(null);
  final _backFile = ValueNotifier<PlatformFile?>(null);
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
      final step = _case?.stepOf('IDENTITY');
      if (step?.identityType != null) {
        _identityType.value = step!.identityType;
      }
      _isLoading.value = false;
    }
  }

  Future<void> _pickFile({required bool isFront}) async {
    final List<PlatformFile>? files = await showFileTypePickerDialog(
      context,
      isMultipleFile: false,
    );

    if (files == null || files.isEmpty || !mounted) return;

    if (isFront) {
      _frontFile.value = files.first;
    } else {
      _backFile.value = files.first;
    }
  }

  Future<String?> _uploadSingleFile(PlatformFile file) async {
    if (file.bytes == null) return null;
    final uploaded = await FileUploadHelper().uploadRawFiles(
      files: [(bytes: file.bytes!, fileName: file.name)],
      folder: StorageFolder.verification,
    );
    return uploaded.isNotEmpty ? uploaded.first.blobUrl : null;
  }

  Future<void> _submit() async {
    final isDriverLicense = _identityType.value == 'DRIVING_LICENSE';

    if (_identityType.value == null) {
      _showSnackBar('Please select an identity type', isError: true);
      return;
    }
    if (_frontFile.value == null) {
      _showSnackBar(
        isDriverLicense
            ? 'Please upload the front of your Driving License'
            : 'You must upload your Passport Document',
        isError: true,
      );
      return;
    }
    if (isDriverLicense && _backFile.value == null) {
      _showSnackBar(
        'Please upload the back of your Driving License',
        isError: true,
      );
      return;
    }

    _isSubmitting.value = true;
    try {
      String? frontUrl;
      String? backUrl;

      if (_frontFile.value != null) {
        frontUrl = await _uploadSingleFile(_frontFile.value!);
      }
      if (isDriverLicense && _backFile.value != null) {
        backUrl = await _uploadSingleFile(_backFile.value!);
      }

      final result = await ref
          .read(verificationViewModelProvider.notifier)
          .submitIdentity(
            identityType: _identityType.value!,
            frontUrl: frontUrl,
            backUrl: backUrl,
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
          _showSnackBar(errorMessage, isError: true);
        } else {
          _showSnackBar('Identity submitted successfully', isError: false);
          _loadCase();
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error: $e', isError: true);
      }
    } finally {
      _isSubmitting.value = false;
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    _identityType.dispose();
    _frontFile.dispose();
    _backFile.dispose();
    _isSubmitting.dispose();
    _isLoading.dispose();
    super.dispose();
  }

  String? _getFileNameFromUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    try {
      final uri = Uri.parse(url);
      if (uri.pathSegments.isNotEmpty) {
        return uri.pathSegments.last;
      }
    } catch (_) {}
    return url;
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

              final step = _case?.stepOf('IDENTITY');
              final isSubmitted = step?.isSubmitted ?? false;
              final stepStatus = step?.status ?? 'pending';

              String effectiveStatus;
              String title;
              String message;

              if (stepStatus == 'rejected') {
                effectiveStatus = 'rejected';
                title = 'Identity Verification Failed';
                final reason = step?.rejectionReason;
                final note = step?.rejectionNote;

                message =
                    (reason != null && reason.isNotEmpty) ||
                        (note != null && note.isNotEmpty)
                    ? '${reason != null && reason.isNotEmpty ? '(${reason.toTitleCaseFromSnake}) ' : ''}${note ?? ''}'
                          .trim()
                    : 'We couldn\'t verify your Identity. Please review details and try again.';
              } else if (stepStatus == 'approved') {
                effectiveStatus = 'approved';
                title = 'Identity Verified';
                message = 'Your Identity has been successfully verified.';
              } else if (stepStatus == "submitted") {
                effectiveStatus = 'submitted';
                title = 'Identity Under Review';
                message =
                    'Your Identity documents are currently being reviewed.';
              } else {
                effectiveStatus = 'pending';
                title = 'Identity Verification';
                message = 'Please complete your Identity verification process.';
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
                    const IdentityNoticeBanner(),
                    const SizedBox(height: AppDimens.md),
                    const Text(
                      'Step 2 : Identity',
                      style: TextStyle(
                        fontSize: AppDimens.fontXl2,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.md),
                    const Text(
                      'Select one',
                      style: TextStyle(
                        fontSize: AppDimens.fontMdLg,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    ValueListenableBuilder<String?>(
                      valueListenable: _identityType,
                      builder: (context, type, _) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _RadioOption(
                              label: 'Driving License',
                              value: 'DRIVING_LICENSE',
                              groupValue: type,
                              onChanged: isSubmitted
                                  ? null
                                  : (v) {
                                      _identityType.value = v;
                                      _frontFile.value = null;
                                      _backFile.value = null;
                                    },
                            ),
                            _RadioOption(
                              label: 'Passport',
                              value: 'PASSPORT',
                              groupValue: type,
                              onChanged: isSubmitted
                                  ? null
                                  : (v) {
                                      _identityType.value = v;
                                      _frontFile.value = null;
                                      _backFile.value = null;
                                    },
                            ),
                            const SizedBox(height: AppDimens.lg),

                            // Conditional File Upload Views
                            if (type == 'DRIVING_LICENSE') ...[
                              const Text(
                                'Upload Front Side',
                                style: TextStyle(
                                  fontSize: AppDimens.fontMdLg,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppDimens.sm),
                              ValueListenableBuilder<PlatformFile?>(
                                valueListenable: _frontFile,
                                builder: (context, file, _) {
                                  final matchesFetchedType =
                                      type == step?.identityType;
                                  final serverUrl = matchesFetchedType
                                      ? step?.file?.frontUrl
                                      : null;
                                  final displayFileName =
                                      file?.name ??
                                      _getFileNameFromUrl(serverUrl);
                                  return FileUploadArea(
                                    fileName: displayFileName,
                                    onTap: isSubmitted
                                        ? null
                                        : () => _pickFile(isFront: true),
                                  );
                                },
                              ),
                              const SizedBox(height: AppDimens.lg),
                              const Text(
                                'Upload Back Side',
                                style: TextStyle(
                                  fontSize: AppDimens.fontMdLg,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppDimens.sm),
                              ValueListenableBuilder<PlatformFile?>(
                                valueListenable: _backFile,
                                builder: (context, file, _) {
                                  final displayFileName =
                                      file?.name ??
                                      _getFileNameFromUrl(step?.file?.backUrl);
                                  return FileUploadArea(
                                    fileName: displayFileName,
                                    onTap: isSubmitted
                                        ? null
                                        : () => _pickFile(isFront: false),
                                  );
                                },
                              ),
                            ] else ...[
                              const Text(
                                'Upload Passport Document',
                                style: TextStyle(
                                  fontSize: AppDimens.fontMdLg,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppDimens.sm),
                              ValueListenableBuilder<PlatformFile?>(
                                valueListenable: _frontFile,
                                builder: (context, file, _) {
                                  final matchesFetchedType =
                                      type == step?.identityType;
                                  final serverUrl = matchesFetchedType
                                      ? (step?.file?.frontUrl ??
                                            step?.file?.passportFileUrl ??
                                            step?.file?.fileUrl)
                                      : null;
                                  final displayFileName =
                                      file?.name ??
                                      _getFileNameFromUrl(serverUrl);
                                  return FileUploadArea(
                                    fileName: displayFileName,
                                    onTap: isSubmitted
                                        ? null
                                        : () => _pickFile(isFront: true),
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
          children: [
            Radio<String>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: AppColors.primary,
              visualDensity: VisualDensity.compact,
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: AppDimens.fontMd,
                color: (onChanged == null && groupValue != value)
                    ? AppColors.textHint
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
