import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/model/get_seekers_detail/get_seekers_detail_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/viewmodel/seekers_list_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/status_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';

Future<void> showAdminSeekerDetailsDialog(
  BuildContext context, {
  required String seekerID,
}) {
  return showDialog(
    context: context,
    builder: (_) => AdminSeekerDetailDialog(seekerID: seekerID),
  );
}

class AdminSeekerDetailDialog extends ConsumerWidget {
  final String seekerID;

  const AdminSeekerDetailDialog({super.key, required this.seekerID});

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
      child: FutureBuilder<GetSeekersDetailResponseData>(
        future: ref
            .read(seekersListViewModelProvider.notifier)
            .fetchSeekerDetail(seekerID),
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
              child: Text('Error loading seeker details: ${snapshot.error}'),
            );
          }

          final seeker = snapshot.data!;

          return Container(
            width: 630,
            padding: const EdgeInsets.all(AppDimens.md),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                DialogHeader(title: seeker.name),
                const SizedBox(height: AppDimens.md),
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  mainAxisSpacing: AppDimens.md,
                  crossAxisSpacing: AppDimens.md,
                  childAspectRatio: 3.1, // Adjusted to prevent overflow
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildGridItem("Email", seeker.email),
                    _buildGridItem("Status", seeker.status, isStatus: true),
                    _buildGridItem("Total Jobs", seeker.totalJobs.toString()),
                    _buildGridItem(
                      "Joined",
                      DateFormat(
                        'MMM dd, yyyy',
                      ).format(DateTime.parse(seeker.joinedAt).toLocal()),
                    ),
                    _buildGridItem("Phone", seeker.phone ?? "N/A"),
                    const SizedBox.shrink(),
                  ],
                ),
                const SizedBox(height: AppDimens.md),
                _buildGridItem(
                  "Recent Activity",
                  seeker.recentActivity == null ||
                          seeker.recentActivity!.isEmpty
                      ? "No recent activity recorded"
                      : seeker.recentActivity!
                            .map(
                              (a) =>
                                  "• ${a.type.replaceAll('_', ' ').toUpperCase()}: ${a.title}",
                            )
                            .join("\n"),
                  isFullWidth: true,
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
