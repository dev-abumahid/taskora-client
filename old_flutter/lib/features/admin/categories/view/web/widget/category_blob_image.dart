import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_read_helper.dart';

class CategoryStorageCache {
  CategoryStorageCache._();
  static final Map<String, String> _readUrlCache = {};

  static Future<String> resolveReadUrl(String blobUrl) async {
    if (blobUrl.isEmpty) return '';
    if (_readUrlCache.containsKey(blobUrl)) {
      return _readUrlCache[blobUrl]!;
    }
    // If it's not an Azure Blob URL (e.g. Unsplash sample URLs) or already has a SAS token, return directly
    if (!blobUrl.contains('blob.core.windows.net') || blobUrl.contains('?sv=') || blobUrl.contains('?sig=')) {
      return blobUrl;
    }
    try {
      final readUrl = await FileReadHelper().getReadUrl(blobUrl);
      _readUrlCache[blobUrl] = readUrl;
      return readUrl;
    } catch (_) {
      return blobUrl;
    }
  }
}

class CategoryBlobImage extends StatefulWidget {
  final String? blobUrl;
  final Uint8List? memoryBytes;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;

  const CategoryBlobImage({
    super.key,
    this.blobUrl,
    this.memoryBytes,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
  });

  @override
  State<CategoryBlobImage> createState() => _CategoryBlobImageState();
}

class _CategoryBlobImageState extends State<CategoryBlobImage> {
  Future<String>? _resolvedUrlFuture;

  @override
  void initState() {
    super.initState();
    _initFuture();
  }

  @override
  void didUpdateWidget(covariant CategoryBlobImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.blobUrl != widget.blobUrl) {
      _initFuture();
    }
  }

  void _initFuture() {
    final url = widget.blobUrl;
    if (url != null && url.isNotEmpty) {
      _resolvedUrlFuture = CategoryStorageCache.resolveReadUrl(url);
    } else {
      _resolvedUrlFuture = null;
    }
  }

  Widget _defaultPlaceholder() {
    return widget.placeholder ??
        Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.primaryNew.withValues(alpha: 0.08),
            borderRadius: widget.borderRadius ?? BorderRadius.circular(6),
          ),
          child: const Center(
            child: Icon(
              Icons.category_rounded,
              color: AppColors.primaryNew,
              size: 20,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.memoryBytes != null && widget.memoryBytes!.isNotEmpty) {
      return ClipRRect(
        borderRadius: widget.borderRadius ?? BorderRadius.zero,
        child: Image.memory(
          widget.memoryBytes!,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
        ),
      );
    }

    if (widget.blobUrl == null || widget.blobUrl!.isEmpty) {
      return _defaultPlaceholder();
    }

    return FutureBuilder<String>(
      future: _resolvedUrlFuture,
      builder: (context, snapshot) {
        final resolvedUrl = snapshot.data ?? widget.blobUrl!;
        return ClipRRect(
          borderRadius: widget.borderRadius ?? BorderRadius.zero,
          child: Image.network(
            resolvedUrl,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
            loadingBuilder: (ctx, child, progress) {
              if (progress == null) return child;
              return Container(
                width: widget.width,
                height: widget.height,
                color: const Color(0xFFF3F4F6),
                child: const Center(
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryNew,
                    ),
                  ),
                ),
              );
            },
            errorBuilder: (_, _, _) => _defaultPlaceholder(),
          ),
        );
      },
    );
  }
}
