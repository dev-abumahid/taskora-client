import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_providers_detail/get_providers_detail_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/viewmodel/providers_list_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/status_widget.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<void> showAdminProvidersDetailDialog(
  BuildContext context, {
  required String providerID,
}) {
  return showDialog(
    context: context,
    builder: (_) => AdminProviderDetailDialog(providerID: providerID),
  );
}

class AdminProviderDetailDialog extends ConsumerWidget {
  final String providerID;

  const AdminProviderDetailDialog({super.key, required this.providerID});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      insetPadding: const EdgeInsets.symmetric(
        vertical: AppDimens.appBarHeight,
      ),
      child: FutureBuilder<GetProvidersDetailResponseData>(
        future: ref
            .read(providersListViewModelProvider.notifier)
            .fetchProviderDetail(providerID),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 300,
              width: 600,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(AppDimens.md),
              child: Text('Error loading provider details: ${snapshot.error}'),
            );
          }

          final provider = snapshot.data!;

          return Container(
            width: 630,
            padding: const EdgeInsets.all(AppDimens.md),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                DialogHeader(title: provider.name ?? "N/A"),
                const SizedBox(height: AppDimens.md),
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  mainAxisSpacing: AppDimens.md,
                  crossAxisSpacing: AppDimens.md,
                  childAspectRatio: 3.1, // Adjusted to prevent overflow
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildGridItem("Email", provider.email ?? "N/A"),
                    _buildGridItem("Phone", provider.phone ?? "N/A"),
                    _buildGridItem("Category", provider.category ?? "N/A"),
                    _buildGridItem(
                      "Joined",
                      DateFormat(
                        'MMM dd, yyyy',
                      ).format(DateTime.parse(provider.joinedAt).toLocal()),
                    ),
                    _buildGridItem(
                      "Rating",
                      provider.rating?.toString() ?? '0.0',
                      isRating: true,
                    ),
                    _buildGridItem(
                      "Verification",
                      provider.verificationStatus,
                      isStatus: true,
                    ),
                    _buildGridItem("Status", provider.status, isStatus: true),
                    _buildGridItem(
                      "Earnings",
                      currencyFormat(provider.currency, provider.totalEarnings),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.md),
                _buildGridItem(
                  "Recent Activity",
                  provider.recentActivity == null ||
                          provider.recentActivity!.isEmpty
                      ? "No recent activity recorded"
                      : provider.recentActivity!
                            .map(
                              (a) =>
                                  "• ${a.type.replaceAll('_', ' ').toUpperCase()}: ${a.title}",
                            )
                            .join("\n"),
                  isFullWidth: true,
                ),
                const SizedBox(height: AppDimens.md),
                Align(
                  alignment: Alignment.center,
                  child: PrimaryButton(
                    label: "View Verification Details",
                    width: 250,
                    height: 40,
                    onPressed: () {
                      context.pop();
                      context.go(
                        RouteNames.adminVerifyVerification,
                        extra: {'providerID': provider.id},
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
        },
      ),
    );
  }

  Widget _buildGridItem(
    String label,
    String value, {
    bool isFullWidth = false,
    bool isRating = false,
    bool isStatus = false,
  }) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: const Color(0xE8E8E8).withOpacity(0.38),
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.smMd,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              fontSize: AppDimens.fontSm,
            ),
          ),
          isStatus
              ? Padding(
                  padding: const EdgeInsets.only(top: AppDimens.xs),
                  child: buildStatus(value),
                )
              : isRating
              ? Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFFFFB400), size: 16),
                    const SizedBox(width: 4),
                    Text(value),
                  ],
                )
              : Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.w500,
                  ),
                ),
        ],
      ),
    );
  }
}
