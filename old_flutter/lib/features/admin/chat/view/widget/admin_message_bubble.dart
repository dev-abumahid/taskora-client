import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/view/widget/admin_message_attachment_item.dart';

class AdminMessageBubble extends StatelessWidget {
  final bool isMe;
  final String message;
  final String time;
  final List<String>? attachments;

  const AdminMessageBubble({
    super.key,
    required this.isMe,
    required this.message,
    required this.time,
    this.attachments,
  });

  @override
  Widget build(BuildContext context) {
    final hasAttachments = attachments != null && attachments!.isNotEmpty;
    final hasMessage = message.trim().isNotEmpty;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppDimens.xs),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            // ─── MAIN BUBBLE CONTAINER ───
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppDimens.sm,
                horizontal: AppDimens.md,
              ),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.5,
              ),
              decoration: BoxDecoration(
                color: isMe ? AppColors.primary : const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                border: isMe ? null : Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Message Text String
                  if (hasMessage)
                    Text(
                      message,
                      style: TextStyle(
                        color: isMe
                            ? AppColors.textWhite
                            : const Color(0xFF0E0E0E),
                        fontSize: AppDimens.fontLg,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),

            // 2. Attachments Layout Section (🟢 NOW SECURELY INSIDE CONSTRAINED BUBBLE)
            if (hasMessage && hasAttachments)
              const SizedBox(height: AppDimens.md),
            if (hasAttachments)
              Wrap(
                spacing: AppDimens.sm,
                runSpacing: AppDimens.sm,
                children: attachments!
                    .map(
                      (attachment) => AdminMessageAttachmentItem(
                        url: attachment,
                        isMe: isMe,
                      ),
                    )
                    .toList(),
              ),

            // ─── TIMESTAMP LABEL LAYER ───
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    time,
                    style: const TextStyle(
                      color: Color(0xFF6D6D6D),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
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
