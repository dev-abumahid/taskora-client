import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_messages/get_messages_response_data.dart';

class JobPreviewCard extends StatelessWidget {
  final JobPreview jobPreview;
  final bool isMe;

  const JobPreviewCard({
    super.key,
    required this.jobPreview,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.sm),
      decoration: BoxDecoration(
        color: isMe ? Colors.white.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: isMe ? Colors.white24 : AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            jobPreview.title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimens.fontMd,
              color: isMe ? Colors.white : AppColors.textPrimary,
            ),
          ),
          Text(
            "${jobPreview.category.name} • ${currencyFormat("AUD", jobPreview.budgetPrice)} • ${jobPreview.locationText}",
            style: TextStyle(
              fontSize: AppDimens.fontSm,
              color: isMe ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
