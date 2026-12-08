import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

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
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
                borderRadius: BorderRadius.circular(8),
                image: isImage && file.bytes != null
                    ? DecorationImage(
                        image: MemoryImage(file.bytes!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: isImage && file.bytes != null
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
                file.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Color(0xFF616161)),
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
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
