import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

const _imageExtensions = ['jpg', 'jpeg', 'png', 'webp'];

class AttachmentPreviewItem extends StatelessWidget {
  final PlatformFile file;
  final VoidCallback onRemove;

  const AttachmentPreviewItem({
    super.key,
    required this.file,
    required this.onRemove,
  });

  bool get isImage {
    return _imageExtensions.contains(file.extension?.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                image: isImage && file.bytes != null
                    ? DecorationImage(
                        image: MemoryImage(file.bytes!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: !isImage || file.bytes == null
                  ? const Icon(
                      Icons.insert_drive_file,
                      color: Color(0xFF9CA3AF),
                    )
                  : null,
            ),
            const SizedBox(height: AppDimens.xs),
            SizedBox(
              width: 70,
              child: Text(
                file.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppDimens.fontXs,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
          ],
        ),
        Positioned(
          right: 0,
          top: 0,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
