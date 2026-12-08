import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_messages/get_messages_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_message/post_message_request.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/job_preview_card.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/message_attachment_item.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/message_status.dart';

class MessageBubble extends StatelessWidget {
  final bool isMe;
  final String message;
  final String time;
  final String? status;
  final JobPreview? jobPreview;
  final List<PostMessageAttachment>? attachments;

  const MessageBubble({
    super.key,
    required this.isMe,
    required this.message,
    required this.time,
    this.status,
    this.jobPreview,
    this.attachments,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppDimens.xs),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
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
                  if (jobPreview != null) ...[
                    JobPreviewCard(jobPreview: jobPreview!, isMe: isMe),
                    const SizedBox(height: AppDimens.sm),
                  ],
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
            const SizedBox(height: AppDimens.xs),
            if (attachments != null && attachments!.isNotEmpty) ...[
              const SizedBox(height: AppDimens.sm),
              Wrap(
                spacing: AppDimens.sm, // Horizontal spacing between items
                runSpacing:
                    AppDimens.sm, // Vertical spacing between rows of items
                children: attachments!
                    .map(
                      (attachment) => MessageAttachmentItem(
                        attachment: attachment,
                        isMe: isMe,
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 7,
              children: [
                Text(
                  time,
                  style: const TextStyle(
                    color: Color(0xFF6D6D6D),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if (isMe && status != null) ...[
                  const SizedBox(width: AppDimens.xs),
                  MessageStatus(status: status!),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
