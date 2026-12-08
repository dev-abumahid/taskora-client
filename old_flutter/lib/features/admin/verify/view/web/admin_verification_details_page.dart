import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/models/verification_submission.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/view/web/dialogs/reject_verification_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/viewmodel/verification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_read_helper.dart';
import 'package:url_launcher/url_launcher_string.dart';

class AdminVerificationDetailsPage extends ConsumerStatefulWidget {
  final String providerId;

  const AdminVerificationDetailsPage({super.key, required this.providerId});

  @override
  ConsumerState<AdminVerificationDetailsPage> createState() =>
      _AdminVerificationDetailsPageState();
}

class _AdminVerificationDetailsPageState
    extends ConsumerState<AdminVerificationDetailsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(verificationDetailsViewModelProvider(widget.providerId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(
      verificationDetailsViewModelProvider(widget.providerId),
    );

    return Padding(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageBar(title: "Verification Details"),
          const SizedBox(height: AppDimens.lg),
          Expanded(
            child: state.when(
              data: (verificationCase) {
                if (verificationCase == null) {
                  return const Center(
                    child: Text("Verification Case not found"),
                  );
                }
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderInfo(verificationCase),
                      const SizedBox(height: AppDimens.xl),
                      ...verificationCase.steps.map(
                        (step) => _buildStepCard(context, ref, step),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text("Error: $err")),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderInfo(VerificationCase vCase) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Status", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(vCase.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _getStatusColor(vCase.status)),
                ),
                child: Text(
                  vCase.status.toUpperCase(),
                  style: TextStyle(
                    color: _getStatusColor(vCase.status),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepCard(
    BuildContext context,
    WidgetRef ref,
    VerificationStep step,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.lg),
      padding: const EdgeInsets.all(AppDimens.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getStepTitle(step.stepType),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: AppDimens.md),
          if (step.abn != null) Text("ABN: ${step.abn}"),
          if (step.idNumber != null)
            Text("ID: ${step.idNumber} (${step.identityType})"),
          if (step.rightToWorkStatus != null)
            Text("Right to Work: ${step.rightToWorkStatus}"),
          if (step.citizenDocumentType != null)
            Text("Document Type: ${step.citizenDocumentType}"),

          // if (step.policeRefNo != null)
          //   Text("Police Ref No: ${step.policeRefNo}"),
          Builder(
            builder: (context) {
              final allFiles = <VerificationFile>[];
              if (step.file != null) allFiles.add(step.file!);
              if (step.files != null) {
                // Some backends might return multiple file properties in one object, or multiple objects
                for (final f in step.files!) {
                  if (f.fileUrl.isNotEmpty) {
                    allFiles.add(f);
                  }
                  if (f.passportFileUrl != null &&
                      f.passportFileUrl!.isNotEmpty) {
                    allFiles.add(
                      VerificationFile(
                        fileUrl: f.passportFileUrl!,
                        label: 'Passport',
                      ),
                    );
                  }
                  if (f.vevoFileUrl != null && f.vevoFileUrl!.isNotEmpty) {
                    allFiles.add(
                      VerificationFile(
                        fileUrl: f.vevoFileUrl!,
                        label: 'VEVO Check',
                      ),
                    );
                  }
                }
              }

              if (allFiles.isEmpty) return const SizedBox.shrink();

              return Column(
                children: allFiles.map((f) {
                  return Padding(
                    padding: const EdgeInsets.only(top: AppDimens.md),
                    child: Container(
                      padding: const EdgeInsets.all(AppDimens.md),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        border: Border.all(color: AppColors.cardBorder),
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: const Icon(
                              Icons.insert_drive_file,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(width: AppDimens.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  f.label != null
                                      ? "Document Attached: ${f.label}"
                                      : "Document Attached",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  "File Uploaded",
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => _viewFile(f.fileUrl),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.shade600,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              minimumSize: Size.zero,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                            child: const Text("View"),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () => _viewFile(f.fileUrl),
                            icon: const Icon(Icons.file_download_outlined),
                            color: Colors.black87,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: AppDimens.lg),
          if (step.status == 'submitted') ...[
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: "Reject",
                    onPressed: () => _onReject(context, ref, step),
                    isOutlined: true,
                    borderSide: const BorderSide(color: Colors.red),
                    textColor: Colors.red,
                  ),
                ),
                const SizedBox(width: AppDimens.md),
                Expanded(
                  child: PrimaryButton(
                    label: "Approve",
                    onPressed: () => _onApprove(context, ref, step),
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ] else ...[
            Row(
              children: [
                const Spacer(),
                if (step.status == 'approved')
                  const Text(
                    "APPROVED",
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (step.status == 'rejected')
                  const Text(
                    "REJECTED",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ],
          if (step.rejectionReason != null) ...[
            const SizedBox(height: AppDimens.sm),
            Text(
              "Rejection Reason: ${step.rejectionReason}",
              style: const TextStyle(color: Colors.red),
            ),
          ],
        ],
      ),
    );
  }

  void _onApprove(BuildContext context, WidgetRef ref, VerificationStep step) {
    try {
      ref
          .read(verificationUpdateServiceProvider)
          .updateStepStatus(widget.providerId, step.id, 'approved');
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _onReject(
    BuildContext context,
    WidgetRef ref,
    VerificationStep step,
  ) async {
    try {
      final result = await showDialog<Map<String, String>>(
        context: context,
        builder: (context) => const RejectVerificationDialog(),
      );

      if (result != null) {
        ref
            .read(verificationUpdateServiceProvider)
            .updateStepStatus(
              widget.providerId,
              step.id,
              'rejected',
              rejectionReason: result['reason'],
              rejectionNote: result['note'],
            );
      }
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  String _getStepTitle(String type) {
    switch (type) {
      case 'BUSINESS':
        return 'Australian Registration Document';
      case 'IDENTITY':
        return 'Identity Document';
      case 'SELFIE':
        return 'Real Time Selfie';
      case 'RIGHT_TO_WORK':
        return 'Work Authorization';
      case 'POLICE_CHECK':
        return 'National Crime Check';
      default:
        return type;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _viewFile(String blobUrl) async {
    try {
      final helper = FileReadHelper();
      final readUrl = await helper.getReadUrl(blobUrl);
      if (await canLaunchUrlString(readUrl)) {
        await launchUrlString(readUrl);
      }
    } catch (e) {
      debugPrint('Error getting read URL: $e');
    }
  }
}
