import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_read_helper.dart';
import '../data/blog_repository.dart';

const blogCategoryIcons = {
  'Tips & Guides': Icons.lightbulb_outline_rounded,
  'For Service Seekers': Icons.groups_outlined,
  'For Providers': Icons.work_outline_rounded,
  'Platform Updates': Icons.campaign_outlined,
};

/// Public covers can be loaded by guests. Private Azure blobs need a SAS URL.
class BlogCover extends StatefulWidget {
  final String url;
  final double? height;
  final double? width;

  const BlogCover(this.url, {super.key, this.width, this.height});

  @override
  State<BlogCover> createState() => _BlogCoverState();
}

class _BlogCoverState extends State<BlogCover> {
  Future<String>? _readUrl;

  void _resolve() {
    final uri = Uri.tryParse(widget.url);
    const privateFolders = {
      'reports',
      'verification',
      'refund-requests',
      'support',
      'warning-threads',
    };
    _readUrl =
        uri != null &&
            uri.host.endsWith('.blob.core.windows.net') &&
            !uri.queryParameters.containsKey('sig') &&
            uri.pathSegments.skip(1).take(1).any(privateFolders.contains)
        ? FileReadHelper().getReadUrl(widget.url)
        : null;
  }

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(BlogCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.url != oldWidget.url) _resolve();
  }

  Widget _image(String url) => Image.network(
    url,
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => const Icon(Icons.image_outlined),
  );

  @override
  Widget build(BuildContext context) => Container(
    width: widget.width,
    height: widget.height,
    color: const Color(0xFFEAF1FD),
    child: _readUrl == null
        ? _image(widget.url)
        : FutureBuilder<String>(
            future: _readUrl,
            builder: (_, snapshot) =>
                snapshot.connectionState == ConnectionState.done &&
                    snapshot.hasData
                ? _image(snapshot.requireData)
                : const Icon(Icons.image_outlined),
          ),
  );
}

class BlogLoadError extends StatelessWidget {
  final Object error;
  final VoidCallback retry;
  const BlogLoadError(this.error, this.retry, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(blogError(error, 'Could not load articles. Please try again.')),
        TextButton(onPressed: retry, child: const Text('Retry')),
      ],
    ),
  );
}

class BlogPagination extends StatelessWidget {
  final BlogResults results;
  final ValueChanged<int> onPage;
  const BlogPagination(this.results, this.onPage, {super.key});

  @override
  Widget build(BuildContext context) {
    if (results.totalPages <= 1 && results.page == 1) {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Previous page',
          onPressed: results.page > 1 ? () => onPage(results.page - 1) : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Text('Page ${results.page} of ${results.totalPages}'),
        IconButton(
          tooltip: 'Next page',
          onPressed: results.page < results.totalPages
              ? () => onPage(results.page + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
