import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/model/create_job_request.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

/// Shows the task preview dialog.
///
/// Returns `true` when the user taps "Post Request", `false` / `null` otherwise.
Future<bool?> showTaskPreviewDialog(
  BuildContext context, {
  required String title,
  required String location,
  required String category,
  required String duration,
  required String dateLabel,
  required String budget,
  required String description,
  required List<JobPhotoRequest> photos,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => TaskPreviewDialog(
      title: title,
      location: location,
      category: category,
      duration: duration,
      dateLabel: dateLabel,
      budget: budget,
      description: description,
      photos: photos,
    ),
  );
}

class TaskPreviewDialog extends StatelessWidget {
  final String title;
  final String location;
  final String category;
  final String duration;
  final String dateLabel;
  final String budget;
  final String description;
  final List<JobPhotoRequest> photos;

  const TaskPreviewDialog({
    super.key,
    required this.title,
    required this.location,
    required this.category,
    required this.duration,
    required this.dateLabel,
    required this.budget,
    required this.description,
    required this.photos,
  });

  @override
  Widget build(BuildContext context) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.lg,
            AppDimens.mdLg,
            AppDimens.sm,
            0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ───────────────────────────────────────────────────
              Row(
                children: [
                  const Text(
                    'Preview Your Service',
                    style: TextStyle(
                      fontSize: AppDimens.fontXl2,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => context.pop(false),
                    icon: const Icon(Icons.close, color: AppColors.error),
                  ),
                ],
              ),
              const Text(
                'Review your job details and choose your payment preference before posting.',
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              SizedBox(height: AppDimens.lg),

              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.cardBorder,
              ),

              // ── Scrollable body ──────────────────────────────────────────
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(0, AppDimens.lg, 0, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Service title (blue)
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: AppDimens.fontXl2,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),

                      const SizedBox(height: AppDimens.mdLg),

                      // ── Info grid ──────────────────────────────────────────
                      _InfoRow(
                        label: 'Location',
                        value: location.isNotEmpty ? location : '—',
                      ),
                      const SizedBox(height: AppDimens.sm),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _InfoRow(
                              label: 'Category',
                              value: category.isNotEmpty ? category : '—',
                            ),
                          ),
                          const SizedBox(width: AppDimens.md),
                          Expanded(
                            child: _InfoRow(
                              label: 'Duration',
                              value: dateLabel.isNotEmpty
                                  ? '$duration  $dateLabel'
                                  : duration,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimens.sm),
                      _InfoRow(label: 'Budget', value: budget),

                      const SizedBox(height: AppDimens.mdLg),

                      // ── Description ────────────────────────────────────────
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: AppDimens.fontMd,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppDimens.sm),
                      Text(
                        description.isNotEmpty ? description : '—',
                        style: const TextStyle(
                          fontSize: AppDimens.fontMd,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),

                      // ── Photos ─────────────────────────────────────────────
                      if (photos.isNotEmpty) ...[
                        const SizedBox(height: AppDimens.mdLg),
                        const Text(
                          'Photos',
                          style: TextStyle(
                            fontSize: AppDimens.fontMd,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppDimens.sm),
                        SizedBox(
                          height: 100,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: photos.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: AppDimens.sm),
                            itemBuilder: (context, i) {
                              final photo = photos[i];
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusMd,
                                ),
                                child: photo.previewBytes != null
                                    ? Image.memory(
                                        Uint8List.fromList(photo.previewBytes!),
                                        width: 130,
                                        height: 100,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stack) =>
                                            _PhotoPlaceholder(),
                                      )
                                    : Image.network(
                                        photo.fileUrl,
                                        width: 130,
                                        height: 100,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stack) =>
                                            _PhotoPlaceholder(),
                                      ),
                              );
                            },
                          ),
                        ),
                      ],

                      const SizedBox(height: AppDimens.lg),
                    ],
                  ),
                ),
              ),

              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.cardBorder,
              ),

              // ── Actions ──────────────────────────────────────────────────
              const SizedBox(height: AppDimens.lg),

              Flex(
                direction: isMobileOrTablet ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: isMobileOrTablet
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.center,
                children: [
                  // --- Back to Edit Button ---
                  if (isMobileOrTablet)
                    PrimaryButton(
                      label: 'Back to Edit',
                      isOutlined: true,
                      textColor: AppColors.textSecondary,
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                      onPressed: () => context.pop(false),
                    )
                  else
                    Expanded(
                      child: PrimaryButton(
                        label: 'Back to Edit',
                        isOutlined: true,
                        textColor: AppColors.textSecondary,
                        borderSide: const BorderSide(
                          color: AppColors.cardBorder,
                        ),
                        onPressed: () => context.pop(false),
                      ),
                    ),

                  // Dynamic Spacer depending on the layout direction
                  isMobileOrTablet
                      ? const SizedBox(height: AppDimens.md)
                      : const SizedBox(width: AppDimens.md),

                  // --- Post Request Button ---
                  if (isMobileOrTablet)
                    PrimaryButton(
                      label: 'Post Request',
                      postIcon: Icons.arrow_forward_ios_rounded,
                      onPressed: () => context.pop(true),
                    )
                  else
                    Expanded(
                      child: PrimaryButton(
                        label: 'Post Request',
                        postIcon: Icons.arrow_forward_ios_rounded,
                        onPressed: () => context.pop(true),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppDimens.lg),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Helper widgets ────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            '$label :',
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: AppDimens.sm),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      height: 100,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: const Icon(
        Icons.insert_drive_file,
        size: 32,
        color: AppColors.textHint,
      ),
    );
  }
}
