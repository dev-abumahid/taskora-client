import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_messages/get_messages_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/widgets/job_preview_card.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/widgets/message_attachment_item.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/widgets/message_status.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;

  const MessageBubble({super.key, required this.message, required this.isMe});

  String _formatTime(DateTime date) {
    // Convert UTC timestamp to local timezone
    final localDate = date.toLocal();

    // Correct 12-hour calculation
    final hour = localDate.hour % 12 == 0 ? 12 : localDate.hour % 12;
    final minute = localDate.minute.toString().padLeft(2, '0');

    // 12-23 hours evaluate to PM
    final period = localDate.hour >= 12 ? 'PM' : 'AM';

    return "$hour:$minute $period";
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.sm),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            Stack(
              children: [
                ProfilePic(
                  imageUrl: message.senderAvatarUrl ?? '',
                  placeholder: message.senderName ?? 'U',
                  width: 35,
                  height: 35,
                  imageCircular: true,
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppDimens.sm),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.md,
                    vertical: AppDimens.smMd,
                  ),
                  decoration: BoxDecoration(
                    color: isMe ? AppColors.primary : const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(AppDimens.radiusXl),
                      topRight: const Radius.circular(AppDimens.radiusXl),
                      bottomLeft: isMe
                          ? const Radius.circular(AppDimens.radiusXl)
                          : Radius.zero,
                      bottomRight: isMe
                          ? Radius.zero
                          : const Radius.circular(AppDimens.radiusXl),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (message.jobPreview != null) ...[
                        JobPreviewCard(
                          jobPreview: message.jobPreview!,
                          isMe: isMe,
                        ),
                      ],
                      Text(
                        message.body,
                        style: TextStyle(
                          color: isMe ? Colors.white : Colors.black87,
                          fontSize: AppDimens.fontMdLg,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (message.attachments != null &&
                    message.attachments!.isNotEmpty) ...[
                  const SizedBox(height: AppDimens.sm),
                  Wrap(
                    // spacing: AppDimens.sm,
                    // runSpacing: AppDimens.sm,
                    children: message.attachments!
                        .map(
                          (attachment) => MessageAttachmentItem(
                            attachment: attachment,
                            isMe: isMe,
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: AppDimens.sm),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatTime(message.createdAt),
                      style: const TextStyle(
                        color: Color(0xFF6D6D6D),
                        fontSize: AppDimens.fontSm,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: AppDimens.xs),
                      MessageStatus(
                        status: (message.isRead ?? false) ? 'seen' : 'sent',
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
