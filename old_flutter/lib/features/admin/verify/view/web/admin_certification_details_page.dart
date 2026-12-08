import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/models/certification_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/viewmodel/certification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/data/verify_api_service.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:go_router/go_router.dart';

class AdminCertificationDetailsPage extends ConsumerStatefulWidget {
  final String providerId;
  final String providerName;

  const AdminCertificationDetailsPage({
    super.key,
    required this.providerId,
    required this.providerName,
  });

  @override
  ConsumerState<AdminCertificationDetailsPage> createState() =>
      _AdminCertificationDetailsPageState();
}

class _AdminCertificationDetailsPageState
    extends ConsumerState<AdminCertificationDetailsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(providerCertificationsProvider(widget.providerId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(providerCertificationsProvider(widget.providerId));

    return Padding(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageBar(
            title: "Certification Details — ${widget.providerName}",
            onBack: () => context.pop(),
          ),
          const SizedBox(height: AppDimens.lg),
          Expanded(
            child: state.when(
              data: (certifications) {
                if (certifications.isEmpty) {
                  return const Center(
                    child: Text("No certifications found for this provider."),
                  );
                }
                return SingleChildScrollView(
                  child: Column(
                    children: certifications.map((item) {
                      return _CertificationCard(
                        certificationId: item.id,
                        providerId: widget.providerId,
                      );
                    }).toList(),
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

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.xl),
      padding: const EdgeInsets.all(AppDimens.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: state.when(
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
              if (details.status == 'pending') ...[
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
                            _updateStatus(context, ref, details.id, 'accepted'),
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Row(
                  children: [
                    const Spacer(),
                    if (details.status == 'accepted')
                      const Text(
                        "ACCEPTED",
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    if (details.status == 'rejected')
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
            ],
          );
        },
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(AppDimens.lg),
            child: CircularProgressIndicator(),
          ),
        ),
        error: (err, _) => Center(
          child: Text(
            "Failed to load details: $err",
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailField(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.md),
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
