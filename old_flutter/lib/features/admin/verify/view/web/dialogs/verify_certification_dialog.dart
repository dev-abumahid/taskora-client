import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/models/certification_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/viewmodel/certification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/data/verify_api_service.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class VerifyCertificationDialog extends ConsumerStatefulWidget {
  final String providerId;
  final String providerName;

  const VerifyCertificationDialog({
    super.key,
    required this.providerId,
    required this.providerName,
  });

  @override
  ConsumerState<VerifyCertificationDialog> createState() =>
      _VerifyCertificationDialogState();
}

class _VerifyCertificationDialogState
    extends ConsumerState<VerifyCertificationDialog> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(providerCertificationsProvider(widget.providerId));

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(AppDimens.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "Certification Details — ${widget.providerName}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.lg),
            state.when(
              data: (certifications) {
                if (certifications.isEmpty) {
                  return const Center(
                    child: Text("No certifications found for this provider."),
                  );
                }
                return Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: certifications.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: AppDimens.xl),
                    itemBuilder: (context, index) {
                      final item = certifications[index];
                      return _CertificationCard(
                        certificationId: item.id,
                        providerId: widget.providerId,
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text("Error: $err")),
            ),
          ],
        ),
      ),
    );
  }
}

class _CertificationCard extends ConsumerWidget {
  final String certificationId;
  final String providerId;

  const _CertificationCard({
    required this.certificationId,
    required this.providerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(certificationDetailsProvider(certificationId));

    return state.when(
      data: (details) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildDetailField(
                    "Certification / License Name",
                    details.name ?? '-',
                  ),
                ),
                const SizedBox(width: AppDimens.md),
                Expanded(
                  child: _buildDetailField(
                    "License Number",
                    details.licenseNumber ?? '-',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.md),
            _buildDetailField("License Type", details.licenseType ?? '-'),
            const SizedBox(height: AppDimens.lg),
            const Text(
              "Issued from",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppDimens.sm),
            Row(
              children: [
                Expanded(
                  child: _buildDetailField("State", details.state ?? '-'),
                ),
                const SizedBox(width: AppDimens.md),
                Expanded(
                  child: _buildDetailField(
                    "Postal Code",
                    details.postcode ?? '-',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.xl),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: "Reject",
                    onPressed: () =>
                        _updateStatus(context, ref, details.id, 'rejected'),
                    isOutlined: true,
                    borderSide: const BorderSide(color: Colors.red),
                    textColor: Colors.red,
                  ),
                ),
                const SizedBox(width: AppDimens.md),
                Expanded(
                  child: PrimaryButton(
                    label: "Approve",
                    onPressed: () =>
                        _updateStatus(context, ref, details.id, 'approved'),
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(AppDimens.lg),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Padding(
        padding: const EdgeInsets.all(AppDimens.md),
        child: Text(
          "Failed to load details: $err",
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildDetailField(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.sm),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Future<void> _updateStatus(
    BuildContext context,
    WidgetRef ref,
    String certId,
    String status,
  ) async {
    try {
      final api = ref.read(verifyApiServiceProvider);
      await api.updateCertificationStatus(certId, status);

      // Invalidate the detail provider to refetch the updated status
      ref.invalidate(certificationDetailsProvider(certId));
      // Optionally invalidate the list
      ref.invalidate(providerCertificationsProvider(providerId));

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Successfully updated status to $status')),
        );
      }
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}
