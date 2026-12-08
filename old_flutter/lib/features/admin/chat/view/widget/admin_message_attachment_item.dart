import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_read_helper.dart';

class AdminMessageAttachmentItem extends StatefulWidget {
  final String url;
  final bool isMe;

  const AdminMessageAttachmentItem({
    super.key,
    required this.url,
    required this.isMe,
  });

  @override
  State<AdminMessageAttachmentItem> createState() =>
      _AdminMessageAttachmentItemState();
}

class _AdminMessageAttachmentItemState
    extends State<AdminMessageAttachmentItem> {
  late Future<String> _readUrlFuture;
  late String _fileName;

  @override
  void initState() {
    super.initState();
    _readUrlFuture = FileReadHelper().getReadUrl(widget.url);

    try {
      _fileName = Uri.parse(widget.url).pathSegments.last;
    } catch (_) {
      _fileName = 'File';
    }
  }

  Future<void> _handleOnTap(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _readUrlFuture,
      builder: (context, snapshot) {
        final readUrl = snapshot.data ?? widget.url;

        return GestureDetector(
          onTap: () => _handleOnTap(readUrl),
          child: Container(
            width: 96,
            padding: const EdgeInsets.all(AppDimens.xs),
            decoration: BoxDecoration(
              // 🟢 High-contrast styling changes for admin bubbles
              color: widget.isMe
                  ? Colors.black.withOpacity(0.15)
                  : Colors.white,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(
                color: widget.isMe ? Colors.black12 : const Color(0xFFE0E0E0),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: widget.isMe
                        ? Colors.white.withOpacity(0.2)
                        : const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.insert_drive_file,
                    size: 36,
                    color: widget.isMe ? Colors.white : const Color(0xFF9E9E9E),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 80,
                  child: Text(
                    _fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      // 🟢 Restored clear typography logic across backgrounds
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
