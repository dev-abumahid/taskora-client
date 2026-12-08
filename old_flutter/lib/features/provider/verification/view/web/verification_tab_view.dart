import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/title_case.dart';
import 'package:service_marketplace_au_frontend/core/utils/extensions.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_read_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/model/verification_case.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/view/widget/identity_notice.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/viewmodel/verification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:url_launcher/url_launcher.dart';

// ---------------------------------------------------------------------------
// Root widget: loads the case then renders each step
// ---------------------------------------------------------------------------
class VerificationTabView extends ConsumerStatefulWidget {
  const VerificationTabView({super.key});

  @override
  ConsumerState<VerificationTabView> createState() =>
      _VerificationTabViewState();
}

class _VerificationTabViewState extends ConsumerState<VerificationTabView> {
  VerificationCase? _case;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCase();
  }

  Future<void> _loadCase() async {
    final result = await ref
        .read(verificationViewModelProvider.notifier)
        .getCase();
    if (mounted) {
      setState(() {
        _case = result;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final overallStatus = _case?.status ?? 'pending';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.md,
        children: [
          // ── Status banner ──────────────────────────────────────────────
          _StatusBanner(status: overallStatus),

          // ── Step 1: Business Details ────────────────────────────────────
          _StepBusinessDetails(
            step: _case?.stepOf('BUSINESS'),
            onSubmitted: _loadCase,
          ),

          // ── Step 2: Identity ────────────────────────────────────────────
          _StepIdentity(
            step: _case?.stepOf('IDENTITY'),
            onSubmitted: _loadCase,
          ),

          // ── Step 3: Real-time Selfie ────────────────────────────────────
          _StepSelfie(step: _case?.stepOf('SELFIE'), onSubmitted: _loadCase),

          // ── Step 4: Right to Work ───────────────────────────────────────
          _StepRightToWork(
            step: _case?.stepOf('RIGHT_TO_WORK'),
            onSubmitted: _loadCase,
          ),

          // ── Step 5: Police Check ────────────────────────────────────────
          _StepPoliceCheck(
            step: _case?.stepOf('POLICE_CHECK'),
            onSubmitted: _loadCase,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status banner
// ---------------------------------------------------------------------------
class _StatusBanner extends StatelessWidget {
  final String status;
  const _StatusBanner({required this.status});

  @override
  Widget build(BuildContext context) {
    final isApproved = status == 'approved';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.sm,
      ),
      decoration: BoxDecoration(
        color: isApproved ? const Color(0xFFE6F4EA) : const Color(0xFFFFF3CD),
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        border: Border.all(
          color: isApproved ? const Color(0xFF34A853) : const Color(0xFFFFC107),
        ),
      ),
      child: Row(
        spacing: AppDimens.sm,
        children: [
          Icon(
            isApproved ? Icons.verified_outlined : Icons.info_outline,
            color: isApproved
                ? const Color(0xFF34A853)
                : const Color(0xFF996600),
            size: 18,
          ),
          Expanded(
            child: Text(
              isApproved
                  ? 'Your account is verified and approved.'
                  : 'Verification is pending or not approved. You need to upload both ABN and Driving License to get your business approved.',
              style: TextStyle(
                fontSize: AppDimens.fontSm,
                color: isApproved
                    ? const Color(0xFF1B5E20)
                    : const Color(0xFF996600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared step card
// ---------------------------------------------------------------------------
class _StepCard extends StatelessWidget {
  final String stepLabel;
  final String title;
  final VerificationStep? step;
  final Widget child;

  const _StepCard({
    required this.stepLabel,
    required this.title,
    required this.step,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final stepStatus = step?.status ?? 'pending';
    final isSubmitted = step?.isSubmitted ?? false;

    Color badgeColor;
    String badgeLabel;
    if (stepStatus == 'approved') {
      badgeColor = const Color(0xFF34A853);
      badgeLabel = 'Approved';
    } else if (stepStatus == 'rejected') {
      badgeColor = Colors.red;
      badgeLabel = 'Rejected';
    } else if (isSubmitted) {
      badgeColor = AppColors.primary;
      badgeLabel = 'Submitted';
    } else {
      badgeColor = const Color(0xFFFF9800);
      badgeLabel = 'Pending';
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 700),
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        boxShadow: const [
          BoxShadow(
            color: Color(0x207E7E7E),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.sm,
        children: [
          // Header row
          Row(
            children: [
              Expanded(
                child: Text(
                  '$stepLabel : $title',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: AppDimens.fontMdLg,
                  ),
                ),
              ),
              _StatusBadge(label: badgeLabel, color: badgeColor),
            ],
          ),
          if (step?.status == "rejected")
            Container(
              padding: const EdgeInsets.all(AppDimens.sm),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F0),
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (step?.rejectionReason != null &&
                      step!.rejectionReason!.isNotEmpty)
                    Text(
                      'Rejection: ${step!.rejectionReason.toTitleCaseFromSnake}',
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: AppDimens.fontSm,
                      ),
                    ),
                  if (step?.rejectionNote != null &&
                      step!.rejectionNote!.isNotEmpty)
                    Text(
                      'Rejection Reason: ${step!.rejectionNote}',
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: AppDimens.fontSm,
                      ),
                    ),
                ],
              ),
            ),
          const Divider(),
          child,
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.smMd,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: AppDimens.fontSm,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared uploaded file row widget
// ---------------------------------------------------------------------------
class _UploadedFileRow extends StatefulWidget {
  final String fileUrl;
  const _UploadedFileRow({required this.fileUrl});

  @override
  State<_UploadedFileRow> createState() => _UploadedFileRowState();
}

class _UploadedFileRowState extends State<_UploadedFileRow> {
  bool _isLoading = false;

  Future<void> _download() async {
    setState(() => _isLoading = true);
    try {
      final readUrl = await FileReadHelper().getReadUrl(widget.fileUrl);
      final uri = Uri.tryParse(readUrl);
      if (uri != null && mounted) await launchUrl(uri);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to open file: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = Uri.tryParse(widget.fileUrl)?.pathSegments.last ?? 'document';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.sm,
        vertical: AppDimens.sm,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.cardBorder),
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      ),
      child: Row(
        spacing: AppDimens.sm,
        children: [
          const Icon(Icons.insert_drive_file_outlined, color: Colors.red),
          Expanded(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: AppDimens.fontSm),
            ),
          ),
          PrimaryButton(
            label: 'Download',
            width: null,
            height: 36,
            isOutlined: true,
            isLoading: _isLoading,
            prefixIcon: Icons.download,
            textColor: AppColors.primary,
            borderSide: BorderSide(color: AppColors.primary),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            fontSize: AppDimens.fontSm,
            onPressed: _download,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pending file row (picked but not yet uploaded)
// ---------------------------------------------------------------------------
class _PendingFileRow extends StatelessWidget {
  final String fileName;
  final VoidCallback onRemove;
  const _PendingFileRow({required this.fileName, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.sm,
        vertical: AppDimens.sm,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.cardBorder),
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        color: const Color(0xFFF0F4FF),
      ),
      child: Row(
        spacing: AppDimens.sm,
        children: [
          const Icon(
            Icons.insert_drive_file_outlined,
            color: AppColors.primary,
          ),
          Expanded(
            child: Text(
              fileName,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: AppDimens.fontSm),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 18),
            color: AppColors.textSecondary,
            visualDensity: VisualDensity.compact,
            tooltip: 'Remove',
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared drag-and-drop / browse file upload area
// ---------------------------------------------------------------------------
class _FileUploadArea extends StatelessWidget {
  final String label;
  final bool isUploading;
  final VoidCallback onTap;

  const _FileUploadArea({
    required this.label,
    required this.isUploading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isUploading ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AppDimens.xl),
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.cardBorder,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          color: const Color(0xFFF9FAFB),
        ),
        child: isUploading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                spacing: AppDimens.xs,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.upload_outlined,
                    size: 32,
                    color: AppColors.textSecondary,
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppDimens.fontSm,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Drag your Files or ',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppDimens.fontSm,
                          ),
                        ),
                        TextSpan(
                          text: 'browse',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: AppDimens.fontSm,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 1: Business Details
// ---------------------------------------------------------------------------
class _StepBusinessDetails extends ConsumerStatefulWidget {
  final VerificationStep? step;
  final VoidCallback onSubmitted;

  const _StepBusinessDetails({this.step, required this.onSubmitted});

  @override
  ConsumerState<_StepBusinessDetails> createState() =>
      _StepBusinessDetailsState();
}

class _StepBusinessDetailsState extends ConsumerState<_StepBusinessDetails> {
  final _abnController = TextEditingController();
  PlatformFile? _pickedFile;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.step?.abn != null) {
      _abnController.text = widget.step!.abn!;
    }
  }

  @override
  void dispose() {
    _abnController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty || !mounted) return;
    setState(() => _pickedFile = result.files.first);
  }

  Future<void> _submit() async {
    if (_abnController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your ABN'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      String? fileUrl;
      if (_pickedFile != null && _pickedFile!.bytes != null) {
        final uploaded = await FileUploadHelper().uploadRawFiles(
          files: [(bytes: _pickedFile!.bytes!, fileName: _pickedFile!.name)],
          folder: StorageFolder.verification,
        );
        if (!mounted) return;
        if (uploaded.isNotEmpty) fileUrl = uploaded.first.blobUrl;
      }

      final result = await ref
          .read(verificationViewModelProvider.notifier)
          .submitBusiness(abn: _abnController.text.trim(), fileUrl: fileUrl);
      if (!mounted) return;
      _handleResult(result, 'Business details submitted');
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _handleResult(AsyncValue<void> result, String successMsg) {
    if (result.hasError) {
      String msg = "Something went wrong";
      final error = result.error;
      if (error is DioException && error.response?.data != null) {
        msg = error.response?.data['message'] ?? msg;
      } else if (error != null) {
        msg = error.toString();
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    } else {
      ref.read(providerCompletenessViewModelProvider.notifier).refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMsg),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
      widget.onSubmitted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final isRejected = step?.status == 'rejected';
    final isSubmitted = (step?.isSubmitted ?? false) && !isRejected;

    return _StepCard(
      stepLabel: 'Step 1',
      title: 'Business Details',
      step: step,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.sm,
        children: [
          CustomInputBox(
            controller: _abnController,
            labelText: 'Australian Business Registration No.',
            hintText: 'e.g. 46 002 510 054',
            isEditMode: !isSubmitted,
            enabled: !isSubmitted,
            isRequired: true,
            border: BorderSide(width: 1, color: AppColors.cardBorder),
          ),
          const Text(
            'Upload Australian registration document',
            style: TextStyle(
              fontSize: AppDimens.fontSm,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (_pickedFile != null)
            _PendingFileRow(
              fileName: _pickedFile!.name,
              onRemove: () => setState(() => _pickedFile = null),
            )
          else if (step?.file?.fileUrl != null && !isRejected)
            _UploadedFileRow(fileUrl: step!.file!.fileUrl!)
          else
            _FileUploadArea(
              label: 'Upload ABN document (PDF/Image)',
              isUploading: false,
              onTap: _pickFile,
            ),
          if (!isSubmitted)
            PrimaryButton(
              width: 160,
              height: 44,
              label: isRejected ? 'Resubmit' : 'Submit',
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 2: Identity
// ---------------------------------------------------------------------------
class _StepIdentity extends ConsumerStatefulWidget {
  final VerificationStep? step;
  final VoidCallback onSubmitted;

  const _StepIdentity({this.step, required this.onSubmitted});

  @override
  ConsumerState<_StepIdentity> createState() => _StepIdentityState();
}

class _StepIdentityState extends ConsumerState<_StepIdentity> {
  String? _identityType;
  PlatformFile? _frontFile;
  PlatformFile? _backFile;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _identityType = widget.step?.identityType ?? 'PASSPORT';
  }

  Future<void> _pickFile({required bool isFront}) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty || !mounted) return;
    setState(() {
      if (isFront) {
        _frontFile = result.files.first;
      } else {
        _backFile = result.files.first;
      }
    });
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
    final isDriverLicense = _identityType == 'DRIVING_LICENSE';

    if (_identityType == null) {
      _showSnackBar('Please select an identity type', isError: true);
      return;
    }

    final isRejected = widget.step?.status == 'rejected';
    final hasExistingFront = widget.step?.frontUrl != null && !isRejected;
    final hasExistingBack = widget.step?.backUrl != null && !isRejected;

    if (!hasExistingFront && _frontFile == null) {
      _showSnackBar(
        isDriverLicense
            ? 'Please upload the front of your Driving License'
            : 'You must upload your Passport Document',
        isError: true,
      );
      return;
    }

    if (isDriverLicense && !hasExistingBack && _backFile == null) {
      _showSnackBar(
        'Please upload the back of your Driving License',
        isError: true,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      String? frontUrl;
      String? backUrl;

      if (_frontFile != null) {
        frontUrl = await _uploadSingleFile(_frontFile!);
      }
      if (isDriverLicense && _backFile != null) {
        backUrl = await _uploadSingleFile(_backFile!);
      }

      final result = await ref
          .read(verificationViewModelProvider.notifier)
          .submitIdentity(
            identityType: _identityType!,
            frontUrl: frontUrl,
            backUrl: backUrl,
          );

      if (!mounted) return;
      _handleResult(result, 'Identity submitted');
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      _showSnackBar(message, isError: true);
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green.shade600,
      ),
    );
  }

  void _handleResult(AsyncValue<void> result, String successMsg) {
    if (result.hasError) {
      String msg = "Something went wrong";
      final error = result.error;
      if (error is DioException && error.response?.data != null) {
        msg = error.response?.data['message'] ?? msg;
      } else if (error != null) {
        msg = error.toString();
      }
      _showSnackBar(msg, isError: true);
    } else {
      ref.read(providerCompletenessViewModelProvider.notifier).refresh();
      _showSnackBar(successMsg, isError: false);
      widget.onSubmitted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final isRejected = step?.status == 'rejected';
    final isSubmitted = (step?.isSubmitted ?? false) && !isRejected;
    final isDriverLicense = _identityType == 'DRIVING_LICENSE';

    return _StepCard(
      stepLabel: 'Step 2',
      title: 'Identity',
      step: step,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.sm,
        children: [
          const IdentityNoticeBanner(),
          if (!isSubmitted) ...[
            const Text(
              'Select one',
              style: TextStyle(fontSize: AppDimens.fontSm),
            ),
            Row(
              spacing: AppDimens.md,
              children: [
                _RadioOption(
                  label: 'Driving License',
                  value: 'DRIVING_LICENSE',
                  groupValue: _identityType,
                  enabled: !isSubmitted,
                  onChanged: (v) => setState(() {
                    _identityType = v;
                    _frontFile = null;
                    _backFile = null;
                  }),
                ),
                _RadioOption(
                  label: 'Passport',
                  value: 'PASSPORT',
                  groupValue: _identityType,
                  enabled: !isSubmitted,
                  onChanged: (v) => setState(() {
                    _identityType = v;
                    _frontFile = null;
                    _backFile = null;
                  }),
                ),
              ],
            ),
          ],
          if (_identityType != null) ...[
            Text(
              'Selected ID',
              style: TextStyle(
                fontSize: AppDimens.fontSm,
                color: AppColors.textSecondary,
              ),
            ),
            Row(
              spacing: AppDimens.xs,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF34A853),
                  size: 16,
                ),
                Text(
                  isDriverLicense ? 'Driving License' : 'Passport',
                  style: const TextStyle(fontSize: AppDimens.fontSm),
                ),
              ],
            ),
          ],

          if (isDriverLicense) ...[
            const Text(
              'Upload Front Side',
              style: TextStyle(
                fontSize: AppDimens.fontSm,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (_frontFile != null)
              _PendingFileRow(
                fileName: _frontFile!.name,
                onRemove: () => setState(() => _frontFile = null),
              )
            else if (step?.frontUrl != null && !isRejected)
              _UploadedFileRow(fileUrl: step!.frontUrl!)
            else
              _FileUploadArea(
                label: 'Upload front side (PDF/Image)',
                isUploading: false,
                onTap: () => _pickFile(isFront: true),
              ),

            const SizedBox(height: AppDimens.xs),

            const Text(
              'Upload Back Side',
              style: TextStyle(
                fontSize: AppDimens.fontSm,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (_backFile != null)
              _PendingFileRow(
                fileName: _backFile!.name,
                onRemove: () => setState(() => _backFile = null),
              )
            else if (step?.backUrl != null && !isRejected)
              _UploadedFileRow(fileUrl: step!.backUrl!)
            else
              _FileUploadArea(
                label: 'Upload back side (PDF/Image)',
                isUploading: false,
                onTap: () => _pickFile(isFront: false),
              ),
          ] else ...[
            const Text(
              'Upload Passport Document',
              style: TextStyle(
                fontSize: AppDimens.fontSm,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (_frontFile != null)
              _PendingFileRow(
                fileName: _frontFile!.name,
                onRemove: () => setState(() => _frontFile = null),
              )
            else if ((step?.frontUrl ?? step?.file?.fileUrl) != null &&
                !isRejected)
              _UploadedFileRow(
                fileUrl: (step?.frontUrl ?? step?.file?.fileUrl)!,
              )
            else
              _FileUploadArea(
                label: 'Upload identity document (PDF/Image)',
                isUploading: false,
                onTap: () => _pickFile(isFront: true),
              ),
          ],

          const SizedBox(height: AppDimens.sm),

          if (!isSubmitted)
            PrimaryButton(
              width: 160,
              height: 44,
              label: isRejected ? 'Resubmit' : 'Submit',
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 3: Real-time Selfie
// ---------------------------------------------------------------------------
class _StepSelfie extends StatelessWidget {
  final VerificationStep? step;
  final VoidCallback onSubmitted;

  const _StepSelfie({this.step, required this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    final isSubmitted = step?.isSubmitted ?? false;

    return _StepCard(
      stepLabel: 'Step 3',
      title: 'Real time selfie',
      step: step,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.sm,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Expanded(
                child: Text(
                  'Please use our mobile app to complete the real-time selfie verification.',
                  style: TextStyle(
                    fontSize: AppDimens.fontSm,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (isSubmitted)
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF34A853),
                  size: 16,
                ),
                const SizedBox(width: AppDimens.xs),
                const Text(
                  'Selfie verification completed via app',
                  style: TextStyle(
                    fontSize: AppDimens.fontSm,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 4: Right to Work
// ---------------------------------------------------------------------------
class _StepRightToWork extends ConsumerStatefulWidget {
  final VerificationStep? step;
  final VoidCallback onSubmitted;

  const _StepRightToWork({this.step, required this.onSubmitted});

  @override
  ConsumerState<_StepRightToWork> createState() => _StepRightToWorkState();
}

class _StepRightToWorkState extends ConsumerState<_StepRightToWork> {
  String? _status;
  String? _citizenDocumentType;
  PlatformFile? _pickedFile;
  PlatformFile? _passportFile;
  PlatformFile? _vevoFile;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _status = widget.step?.rightToWorkStatus;
    _citizenDocumentType = widget.step?.citizenDocumentType;
  }

  Future<void> _pickFile(void Function(PlatformFile) onPicked) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty || !mounted) return;
    onPicked(result.files.first);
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
    if (_status == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your citizenship status'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final isRejected = widget.step?.status == 'rejected';

    if (_status == 'CITIZEN_PR') {
      if (_citizenDocumentType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select which document you want to submit'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      final hasExistingFile = widget.step?.file?.fileUrl != null && !isRejected;
      if (_pickedFile == null && !hasExistingFile) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please upload a document'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    } else if (_status == 'VISA') {
      final hasExistingPassport =
          widget.step?.file?.passportFileUrl != null && !isRejected;
      final hasExistingVevo =
          widget.step?.file?.vevoFileUrl != null && !isRejected;

      if (_passportFile == null && !hasExistingPassport) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please upload your overseas passport'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      if (_vevoFile == null && !hasExistingVevo) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please upload your VEVO check document'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() => _isSubmitting = true);
    try {
      String? fileUrl;
      String? passportFileUrl;
      String? vevoFileUrl;

      if (_status == 'CITIZEN_PR') {
        fileUrl = await _uploadFile(_pickedFile);
      } else {
        passportFileUrl = await _uploadFile(_passportFile);
        vevoFileUrl = await _uploadFile(_vevoFile);
      }

      if (!mounted) return;

      final result = await ref
          .read(verificationViewModelProvider.notifier)
          .submitRightToWork(
            rightToWorkStatus: _status!,
            citizenDocumentType: _status == 'CITIZEN_PR'
                ? _citizenDocumentType
                : null,
            fileUrl: fileUrl,
            passportFileUrl: passportFileUrl,
            vevoFileUrl: vevoFileUrl,
          );
      if (!mounted) return;
      _handleResult(result, 'Right to work submitted');
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _handleResult(AsyncValue<void> result, String successMsg) {
    if (result.hasError) {
      String msg = "Something went wrong";
      final error = result.error;
      if (error is DioException && error.response?.data != null) {
        msg = error.response?.data['message'] ?? msg;
      } else if (error != null) {
        msg = error.toString();
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    } else {
      ref.read(providerCompletenessViewModelProvider.notifier).refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMsg),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
      widget.onSubmitted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final isRejected = step?.status == 'rejected';
    final isSubmitted = (step?.isSubmitted ?? false) && !isRejected;

    return _StepCard(
      stepLabel: 'Step 4',
      title: 'Work Eligibility Check',
      step: step,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.sm,
        children: [
          const Text(
            'To work as a Provider, you must:\n• Be at least 18 years old\n• Provide valid identification',
            style: TextStyle(fontSize: AppDimens.fontSm),
          ),
          const Text(
            'Are you an Australian Citizen or Permanent Resident?',
            style: TextStyle(
              fontSize: AppDimens.fontSm,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (!isSubmitted)
            Row(
              spacing: AppDimens.md,
              children: [
                _RadioOption(
                  label: 'Yes',
                  value: 'CITIZEN_PR',
                  groupValue: _status,
                  enabled: true,
                  onChanged: (v) => setState(() => _status = v),
                ),
                _RadioOption(
                  label: 'No (I am on a visa)',
                  value: 'VISA',
                  groupValue: _status,
                  enabled: true,
                  onChanged: (v) => setState(() => _status = v),
                ),
              ],
            )
          else if (_status != null)
            Row(
              spacing: AppDimens.xs,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF34A853),
                  size: 16,
                ),
                Text(
                  _status == 'CITIZEN_PR' ? 'Yes' : 'No (I am on a visa)',
                  style: const TextStyle(fontSize: AppDimens.fontSm),
                ),
              ],
            ),
          if (_status == 'CITIZEN_PR') ...[
            const Text(
              'Select which document you want to submit',
              style: TextStyle(
                fontSize: AppDimens.fontSm,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (!isSubmitted)
              Column(
                spacing: AppDimens.xs,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _RadioOption(
                    label: 'Australian or New Zealand Passport',
                    value: 'AU_NZ_PASSPORT',
                    groupValue: _citizenDocumentType,
                    enabled: true,
                    onChanged: (v) => setState(() => _citizenDocumentType = v),
                  ),
                  _RadioOption(
                    label:
                        'Australian Birth Certificate accompanied by a valid photo ID',
                    value: 'BIRTH_CERTIFICATE',
                    groupValue: _citizenDocumentType,
                    enabled: true,
                    onChanged: (v) => setState(() => _citizenDocumentType = v),
                  ),
                  _RadioOption(
                    label: 'Australian Citizenship Certificate',
                    value: 'CITIZENSHIP_CERTIFICATE',
                    groupValue: _citizenDocumentType,
                    enabled: true,
                    onChanged: (v) => setState(() => _citizenDocumentType = v),
                  ),
                ],
              )
            else if (_citizenDocumentType != null)
              Row(
                spacing: AppDimens.xs,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF34A853),
                    size: 16,
                  ),
                  Expanded(
                    child: Text(
                      _citizenDocumentType == 'AU_NZ_PASSPORT'
                          ? 'Australian or New Zealand Passport'
                          : _citizenDocumentType == 'BIRTH_CERTIFICATE'
                          ? 'Australian Birth Certificate accompanied by a valid photo ID'
                          : 'Australian Citizenship Certificate',
                      style: const TextStyle(fontSize: AppDimens.fontSm),
                    ),
                  ),
                ],
              ),
            if (_pickedFile != null)
              _PendingFileRow(
                fileName: _pickedFile!.name,
                onRemove: () => setState(() => _pickedFile = null),
              )
            else if (step?.file?.fileUrl != null && !isRejected)
              _UploadedFileRow(fileUrl: step!.file!.fileUrl!)
            else
              _FileUploadArea(
                label: 'Drag your files or browse',
                isUploading: false,
                onTap: () => _pickFile((f) => setState(() => _pickedFile = f)),
              ),
          ] else if (_status == 'VISA') ...[
            const Text(
              'Upload Your Overseas Passport',
              style: TextStyle(
                fontSize: AppDimens.fontSm,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (_passportFile != null)
              _PendingFileRow(
                fileName: _passportFile!.name,
                onRemove: () => setState(() => _passportFile = null),
              )
            else if (step?.file?.passportFileUrl != null && !isRejected)
              _UploadedFileRow(fileUrl: step!.file!.passportFileUrl!)
            else
              _FileUploadArea(
                label: 'Drag your files or browse',
                isUploading: false,
                onTap: () =>
                    _pickFile((f) => setState(() => _passportFile = f)),
              ),
            const Text(
              'VEVO Entitlement Check',
              style: TextStyle(
                fontSize: AppDimens.fontSm,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (_vevoFile != null)
              _PendingFileRow(
                fileName: _vevoFile!.name,
                onRemove: () => setState(() => _vevoFile = null),
              )
            else if (step?.file?.vevoFileUrl != null && !isRejected)
              _UploadedFileRow(fileUrl: step!.file!.vevoFileUrl!)
            else
              _FileUploadArea(
                label: 'Drag your files or browse',
                isUploading: false,
                onTap: () => _pickFile((f) => setState(() => _vevoFile = f)),
              ),
          ],
          if (!isSubmitted)
            PrimaryButton(
              width: 160,
              height: 44,
              label: isRejected ? 'Resubmit' : 'Submit',
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 5: Police Check
// ---------------------------------------------------------------------------
class _StepPoliceCheck extends ConsumerStatefulWidget {
  final VerificationStep? step;
  final VoidCallback onSubmitted;

  const _StepPoliceCheck({this.step, required this.onSubmitted});

  @override
  ConsumerState<_StepPoliceCheck> createState() => _StepPoliceCheckState();
}

class _StepPoliceCheckState extends ConsumerState<_StepPoliceCheck> {
  final _policeRefController = TextEditingController();
  PlatformFile? _pickedFile;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.step?.policeRefNo != null) {
      _policeRefController.text = widget.step!.policeRefNo!;
    }
  }

  @override
  void dispose() {
    _policeRefController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty || !mounted) return;
    setState(() => _pickedFile = result.files.first);
  }

  Future<void> _submit() async {
    if (_policeRefController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your police check reference number'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      String? fileUrl;
      if (_pickedFile != null && _pickedFile!.bytes != null) {
        final uploaded = await FileUploadHelper().uploadRawFiles(
          files: [(bytes: _pickedFile!.bytes!, fileName: _pickedFile!.name)],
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
      if (!mounted) return;
      _handleResult(result, 'Police check submitted');
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _handleResult(AsyncValue<void> result, String successMsg) {
    if (result.hasError) {
      String msg = "Something went wrong";
      final error = result.error;
      if (error is DioException && error.response?.data != null) {
        msg = error.response?.data['message'] ?? msg;
      } else if (error != null) {
        msg = error.toString();
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    } else if (successMsg.isNotEmpty) {
      ref.read(providerCompletenessViewModelProvider.notifier).refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMsg),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
      widget.onSubmitted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final isRejected = step?.status == 'rejected';
    final isSubmitted = (step?.isSubmitted ?? false) && !isRejected;

    return _StepCard(
      stepLabel: 'Step 5',
      title: 'Police check',
      step: step,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.sm,
        children: [
          CustomInputBox(
            controller: _policeRefController,
            labelText: 'Police Check Reference No.',
            hintText: 'e.g. NCC-REF-2025-0001',
            isEditMode: !isSubmitted,
            enabled: !isSubmitted,
            isRequired: true,
            border: BorderSide(width: 1, color: AppColors.cardBorder),
          ),
          const Text(
            'Upload a National Crime Check',
            style: TextStyle(
              fontSize: AppDimens.fontSm,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (_pickedFile != null)
            _PendingFileRow(
              fileName: _pickedFile!.name,
              onRemove: () => setState(() => _pickedFile = null),
            )
          else if (step?.file?.fileUrl != null && !isRejected)
            _UploadedFileRow(fileUrl: step!.file!.fileUrl!)
          else
            _FileUploadArea(
              label: 'Upload National Crime Check (PDF/Image)',
              isUploading: false,
              onTap: _pickFile,
            ),
          if (!isSubmitted)
            PrimaryButton(
              width: 160,
              height: 44,
              label: isRejected ? 'Resubmit' : 'Submit',
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Radio option helper
// ---------------------------------------------------------------------------
class _RadioOption extends StatelessWidget {
  final String label;
  final String value;
  final String? groupValue;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  const _RadioOption({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          value: value,
          groupValue: groupValue,
          onChanged: enabled ? onChanged : null,
          activeColor: AppColors.primary,
        ),
        Text(label, style: const TextStyle(fontSize: AppDimens.fontSm)),
      ],
    );
  }
}
