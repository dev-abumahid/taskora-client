import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/attachment_preview_item.dart';

class AttachmentPreview extends StatelessWidget {
  final List<PlatformFile> attachments;
  final ValueChanged<int> onRemove;
  const AttachmentPreview({
    super.key,
    required this.attachments,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: attachments.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final file = attachments[index];
          return AttachmentPreviewItem(
            file: file,
            onRemove: () => onRemove(index),
          );
        },
      ),
    );
  }
}
