import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class LandingTaskCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String category;
  final String location;
  final String dueDate;
  final String budget;
  final String timeAgo;
  final VoidCallback? onViewDetails;

  const LandingTaskCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.location,
    required this.dueDate,
    required this.budget,
    required this.timeAgo,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.mdLg,
              AppDimens.mdLg,
              AppDimens.mdLg,
              AppDimens.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: AppDimens.fontLg,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimens.xs),

                // Subtitle
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          _Divider(),

          _Row(label: 'Category', value: category),
          _Divider(),

          _Row(label: 'Location', value: location),
          _Divider(),

          _Row(label: 'Need to be completed by', value: dueDate),
          _Divider(),

          _Row(label: 'Budget', value: budget),
          _Divider(),

          _Row(label: 'Posted', value: timeAgo),

          const SizedBox(height: AppDimens.md),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.mdLg,
              0,
              AppDimens.mdLg,
              AppDimens.mdLg,
            ),
            child: PrimaryButton(
              label: 'View Details',
              onPressed: onViewDetails ?? () {},
              height: 44,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, thickness: 1, color: Color(0xFF015654));
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.mdLg,
        vertical: AppDimens.smMd,
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontSize: AppDimens.fontMd,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
