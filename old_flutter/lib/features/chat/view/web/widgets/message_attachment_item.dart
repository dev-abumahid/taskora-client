// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_read_helper.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_message/post_message_request.dart';

class MessageAttachmentItem extends StatefulWidget {
  final PostMessageAttachment attachment;
  final bool isMe;

  const MessageAttachmentItem({
    super.key,
    required this.attachment,
    required this.isMe,
  });

  @override
  State<MessageAttachmentItem> createState() => _MessageAttachmentItemState();
}

class _MessageAttachmentItemState extends State<MessageAttachmentItem> {
  late Future<String> _readUrlFuture;

  @override
  void initState() {
    super.initState();
    _readUrlFuture = FileReadHelper().getReadUrl(widget.attachment.url);
  }

  @override
  Widget build(BuildContext context) {
    final bool isImage = widget.attachment.mimeType.startsWith('image/');

    return FutureBuilder<String>(
      future: _readUrlFuture,
      builder: (context, snapshot) {
        final readUrl = snapshot.data ?? widget.attachment.url;

        return GestureDetector(
          onTap: () => html.window.open(readUrl, '_blank'),
          child: Container(
            width: 96, // 80 (image/text width) + 2*AppDimens.xs (padding)
            padding: const EdgeInsets.all(AppDimens.xs),
            decoration: BoxDecoration(
              color: widget.isMe ? Colors.white.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    border: Border.all(
                      color: const Color(0xFFE0E0E0),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    image: isImage
                        ? DecorationImage(
                            image: NetworkImage(readUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: isImage
                      ? null
                      : const Icon(
                          Icons.insert_drive_file,
                          size: 40,
                          color: Color(0xFF9E9E9E),
                        ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 80,
                  child: Text(
                    widget.attachment.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF616161),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
