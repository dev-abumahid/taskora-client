import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/blog/data/blog_repository.dart';
import 'package:service_marketplace_au_frontend/features/blog/view/blog_widgets.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

import 'blog_editor_dialog.dart';
import 'blog_panel.dart';

class AdminBlogPage extends ConsumerStatefulWidget {
  const AdminBlogPage({super.key});
  @override
  ConsumerState<AdminBlogPage> createState() => _AdminBlogPageState();
}

class _AdminBlogPageState extends ConsumerState<AdminBlogPage> {
  int _page = 1;
  String _search = '';
  bool _deleting = false;
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _filter(String value) {
    _debounce?.cancel();
    setState(() {
      _search = value.trim();
      _page = 1;
    });
  }

  Future<void> _edit([String? id]) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlogEditorDialog(id: id),
    );
    if (!mounted || saved != true) return;
    ref.invalidate(blogListProvider);
    if (id == null) {
      _searchController.clear();
      _filter('');
    } else {
      ref.invalidate(blogDetailProvider(id));
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(id == null ? 'Article published.' : 'Article saved.'),
      ),
    );
  }

  Future<void> _delete(BlogArticle article, BlogResults page) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        constraints: const BoxConstraints(maxWidth: 440),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Delete article?'),
        content: Text('“${article.title}” will be removed from the blog.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _deleting = true);
    try {
      await ref.read(blogRepositoryProvider).delete(article.id);
      if (!mounted) return;
      if (_page == page.page && _page > 1 && page.items.length == 1) {
        setState(() => _page--);
      }
      ref.invalidate(blogListProvider);
      ref.invalidate(blogDetailProvider(article.id));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Article deleted.')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              blogError(e, 'Could not delete this article. Please try again.'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = blogListProvider((
      page: _page,
      limit: 10,
      search: _search,
      category: '',
    ));
    final result = ref.watch(provider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, bounds) {
          final margin = bounds.maxWidth < 600 ? 16.0 : 32.0;
          final width = (bounds.maxWidth - 2 * margin)
              .clamp(0.0, 1200.0)
              .toDouble();
          final narrow = width < 540;
          final table = width >= 740;
          return ListView(
            padding: EdgeInsets.all(margin),
            children: [
              Center(
                child: SizedBox(
                  width: width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _pageHeading(narrow),
                      SizedBox(height: narrow ? 20 : 28),
                      BlogPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: EdgeInsets.all(narrow ? 16 : 20),
                              child: _toolbar(result.value?.total, narrow),
                            ),
                            if (table) const _TableHeading(),
                            const Divider(height: 1),
                            result.when(
                              skipLoadingOnRefresh: false,
                              loading: () => const Padding(
                                padding: EdgeInsets.all(30),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                              error: (error, _) => BlogLoadError(
                                error,
                                () => ref.invalidate(provider),
                              ),
                              data: (page) => _articles(page, table),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _pageHeading(bool narrow) {
    final heading = Text(
      'Blog articles',
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontSize: narrow ? 27 : 32,
        letterSpacing: -1,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
    final actions = Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
            side: const BorderSide(color: AppColors.cardBorder),
            foregroundColor: AppColors.textPrimary,
          ),
          onPressed: () => context.push(RouteNames.blog),
          icon: const Icon(Icons.visibility_outlined, size: 17),
          label: const Text('View blog'),
        ),
        BlogPrimaryAction(
          label: 'New article',
          icon: Icons.add_rounded,
          onPressed: _deleting ? null : () => _edit(),
        ),
      ],
    );
    return narrow
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 14), actions],
          )
        : Row(
            children: [
              Expanded(child: heading),
              actions,
            ],
          );
  }

  Widget _articles(BlogResults page, bool table) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (page.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            child: Column(
              children: [
                Icon(
                  _search.isEmpty
                      ? Icons.article_outlined
                      : Icons.search_off_rounded,
                  size: 28,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 10),
                Text(
                  _search.isEmpty
                      ? 'No published articles yet'
                      : 'No matching articles',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (_search.isNotEmpty)
                  TextButton(
                    onPressed: _clearSearch,
                    child: const Text('Clear search'),
                  ),
              ],
            ),
          ),
        for (final item in page.items) ...[
          _LibraryRow(
            article: item,
            table: table,
            onEdit: _deleting ? null : () => _edit(item.id),
            onDelete: () => _delete(item, page),
          ),
          if (item != page.items.last) const Divider(height: 1),
        ],
        if (page.totalPages > 1 || page.page > 1) ...[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(8),
            child: IgnorePointer(
              ignoring: _deleting,
              child: BlogPagination(page, (p) => setState(() => _page = p)),
            ),
          ),
        ],
      ],
    );
  }

  void _clearSearch() {
    _searchController.clear();
    _filter('');
  }

  Widget _toolbar(int? count, bool narrow) {
    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            _search.isEmpty ? 'Published articles' : 'Search results',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ],
    );
    final search = TextField(
      controller: _searchController,
      enabled: !_deleting,
      onSubmitted: _filter,
      onChanged: (text) {
        _debounce?.cancel();
        _debounce = Timer(
          const Duration(milliseconds: 300),
          () => _filter(text),
        );
      },
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Search by title',
        filled: true,
        fillColor: AppColors.background,
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchController,
          builder: (_, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close_rounded, size: 17),
                  onPressed: _clearSearch,
                ),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
    );
    return narrow
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [title, const SizedBox(height: 14), search],
          )
        : Row(
            children: [
              Expanded(child: title),
              const SizedBox(width: 14),
              SizedBox(width: 240, child: search),
            ],
          );
  }
}

class _TableHeading extends StatelessWidget {
  const _TableHeading();
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFF5F7FA),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: DefaultTextStyle.merge(
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
        child: const _ArticleColumns(
          article: Text('Article'),
          category: Text('Category'),
          date: Text('Published'),
          action: SizedBox(),
        ),
      ),
    ),
  );
}

class _ArticleColumns extends StatelessWidget {
  final Widget article, category, date, action;
  const _ArticleColumns({
    required this.article,
    required this.category,
    required this.date,
    required this.action,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(flex: 6, child: article),
      const SizedBox(width: 20),
      Expanded(
        flex: 2,
        child: Align(alignment: Alignment.centerLeft, child: category),
      ),
      const SizedBox(width: 16),
      Expanded(flex: 2, child: date),
      const SizedBox(width: 8),
      SizedBox(width: 42, child: action),
    ],
  );
}

class _LibraryRow extends StatelessWidget {
  final BlogArticle article;
  final bool table;
  final VoidCallback? onEdit;
  final VoidCallback onDelete;
  const _LibraryRow({
    required this.article,
    required this.table,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final menu = PopupMenuButton<String>(
      enabled: onEdit != null,
      tooltip: 'Article actions',
      icon: const Icon(
        Icons.more_horiz_rounded,
        color: AppColors.textSecondary,
      ),
      onSelected: (value) {
        switch (value) {
          case 'edit':
            onEdit?.call();
          case 'view':
            context.push(RouteNames.blogArticle(article.id));
          case 'delete':
            onDelete();
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'edit', child: Text('Edit')),
        PopupMenuItem(value: 'view', child: Text('View article')),
        PopupMenuItem(
          value: 'delete',
          child: Text('Delete', style: TextStyle(color: AppColors.error)),
        ),
      ],
    );
    final identity = Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: BlogCover(
            article.coverImage,
            width: table ? 84 : 68,
            height: table ? 60 : 54,
          ),
        ),
        SizedBox(width: table ? 16 : 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                article.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                article.shortDesc,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final category = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF3FC),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        article.category,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryDark,
        ),
      ),
    );
    return InkWell(
      onTap: onEdit,
      hoverColor: const Color(0xFFF7FAFF),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: table ? 20 : 16,
          vertical: 16,
        ),
        child: table
            ? _ArticleColumns(
                article: identity,
                category: category,
                date: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat.yMMMd().format(article.createdAt.toLocal()),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${article.readingTime} min read',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                action: menu,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: identity),
                      menu,
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      category,
                      Text(
                        article.metadata,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
