import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

/// Represents an image item in the picker, either a remote URL or local bytes.
class MultiImagePickerItem {
  final String? url;
  final Uint8List? bytes;
  final String? fileName;

  MultiImagePickerItem({this.url, this.bytes, this.fileName});

  bool get isRemote => url != null;
  bool get isLocal => bytes != null;
}

class MultiImagePicker extends StatefulWidget {
  final List<String> initialImageUrls;
  final String? label;
  final bool isRequired;
  final Function(List<MultiImagePickerItem> images) onChanged;

  const MultiImagePicker({
    super.key,
    required this.initialImageUrls,
    required this.onChanged,
    this.label,
    this.isRequired = false,
  });

  @override
  State<MultiImagePicker> createState() => _MultiImagePickerState();
}

class _MultiImagePickerState extends State<MultiImagePicker> {
  late List<MultiImagePickerItem> _images;

  @override
  void initState() {
    super.initState();
    _images = widget.initialImageUrls
        .map((url) => MultiImagePickerItem(url: url))
        .toList();
  }

  /// Picks multiple images and updates the local state without uploading.
  Future<void> _handlePickImages() async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
      allowMultiple: true,
      withData: true,
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        for (var file in result.files) {
          if (file.bytes != null) {
            _images.add(
              MultiImagePickerItem(bytes: file.bytes, fileName: file.name),
            );
          }
        }
      });
      widget.onChanged(_images);
    }
  }

  void _handleRemove(int index) {
    setState(() {
      _images.removeAt(index);
    });
    widget.onChanged(_images);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimens.sm),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    widget.label!,
                    style: const TextStyle(
                      fontSize: AppDimens.fontLg,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (widget.isRequired)
                  const Text(" *", style: TextStyle(color: AppColors.error)),
              ],
            ),
          ),
        Wrap(
          spacing: AppDimens.md,
          runSpacing: AppDimens.md,
          clipBehavior: Clip.none,
          children: [
            // Render existing and newly picked images
            ..._images.asMap().entries.map((entry) {
              return _AttachmentCard(
                image: entry.value,
                onRemove: () => _handleRemove(entry.key),
              );
            }),

            // Add button
            _AddButton(onTap: _handlePickImages),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Internal Private UI Components
// ---------------------------------------------------------------------------

class _AttachmentCard extends StatelessWidget {
  final MultiImagePickerItem image;
  final VoidCallback onRemove;

  const _AttachmentCard({required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            image: DecorationImage(
              image: image.isRemote
                  ? NetworkImage(image.url!) as ImageProvider
                  : MemoryImage(image.bytes!),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: -8,
          right: -8,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
              ),
              child: const Icon(Icons.close, size: 18, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          color: AppColors.primaryLight.withOpacity(0.5),
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          border: Border.all(color: AppColors.primary, width: 1),
        ),
        child: const Icon(Icons.add, color: AppColors.primary, size: 32),
      ),
    );
  }
}
