import 'package:dio/dio.dart';
import 'package:downloadsfolder/downloadsfolder.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_read_helper.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_message/post_message_request.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/image_viewer.dart';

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
          onTap: () async {
            if (isImage) {
              ImageViewerDialog.show(context, [readUrl], initialIndex: 0);
            } else {
              try {
                // 1. Get temporary directory path
                final directory = await getTemporaryDirectory();
                final tempFilePath =
                    '${directory.path}/${widget.attachment.name}';

                // 2. Download file directly from widget.attachment.url (or readUrl if signed)
                await Dio().download(readUrl, tempFilePath);

                // 3. Save to Downloads folder
                await copyFileIntoDownloadFolder(
                  tempFilePath,
                  widget.attachment.name,
                );

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${widget.attachment.name} saved to Downloads.',
                      ),
                    ),
                  );
                }
              } on DioException catch (e) {
                final errorMessage =
                    e.response?.data?['message'] ?? "Failed to download file";
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(errorMessage)));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Failed to download file: $e")),
                  );
                }
              }
            }
          },
          child: Container(
            width: 96,
            decoration: BoxDecoration(
              color: widget.isMe ? Colors.white.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: widget.isMe ? null : Border.all(color: AppColors.divider),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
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
                const SizedBox(height: AppDimens.xs),
                SizedBox(
                  width: 80,
                  child: Text(
                    widget.attachment.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppDimens.fontXs,
                      color: widget.isMe
                          ? Colors.white
                          : const Color(0xFF616161),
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
