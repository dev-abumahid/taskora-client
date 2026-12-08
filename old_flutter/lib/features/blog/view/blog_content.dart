import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill_delta_from_html/flutter_quill_delta_from_html.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:markdown_quill/markdown_quill.dart';

import 'blog_markdown.dart';
import 'blog_widgets.dart';

export 'blog_markdown.dart' show blogDeltaToMarkdown, blogMarkdownDelta;

/// Older articles may contain HTML. New and edited bodies use Markdown.
Document blogDocument(String body) {
  if (body.trim().isEmpty) return Document();
  final html = RegExp(
    r'^\s*<(?:!doctype\s+html|[a-z][\w-]*(?:\s[^>]*|/?)>)',
    caseSensitive: false,
  ).hasMatch(body);
  final delta = html
      ? HtmlToDelta().convert(body, transformTableAsEmbed: false)
      : blogMarkdownDelta(body);
  if (delta.isEmpty) return Document();
  final last = delta.last.value;
  if (last is! String || !last.endsWith('\n')) delta.insert('\n');
  return Document.fromDelta(delta);
}

class BlogEmbedBuilder extends EmbedBuilder {
  const BlogEmbedBuilder();
  @override
  String get key => 'blog-embed';

  @override
  Widget build(BuildContext context, EmbedContext embedContext) {
    final embed = embedContext.node.value;
    if (embed.type == 'image' && embed.data is String) {
      return BlogCover(embed.data as String, height: 220);
    }
    if (embed.type == 'divider' || embed.type == 'hr') return const Divider();
    if (embed.type == EmbeddableTable.tableType && embed.data is String) {
      return _ArticleTable(embed.data as String);
    }
    return Text(embed.data.toString());
  }
}

class _ArticleTable extends StatelessWidget {
  const _ArticleTable(this.source);

  final String source;

  @override
  Widget build(BuildContext context) {
    final nodes = md.Document(
      encodeHtml: false,
      extensionSet: md.ExtensionSet.gitHubFlavored,
    ).parse(source);
    final table = nodes
        .whereType<md.Element>()
        .where((e) => e.tag == 'table')
        .firstOrNull;
    if (table == null) return Text(source);
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder.all(color: colors.outlineVariant),
        children: [
          for (final row in blogTableRows(table))
            TableRow(
              children: [
                for (final cell in row)
                  Container(
                    constraints: const BoxConstraints(maxWidth: 256),
                    color: cell.tag == 'th'
                        ? colors.surfaceContainerHighest
                        : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text.rich(
                      _span(cell),
                      textAlign: switch (cell.attributes['align']) {
                        'right' => TextAlign.right,
                        'center' => TextAlign.center,
                        _ => TextAlign.left,
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  TextSpan _span(md.Node node) {
    if (node is! md.Element) return TextSpan(text: node.textContent);
    return TextSpan(
      style: switch (node.tag) {
        'strong' || 'th' => const TextStyle(fontWeight: FontWeight.bold),
        'em' => const TextStyle(fontStyle: FontStyle.italic),
        'del' => const TextStyle(decoration: TextDecoration.lineThrough),
        'code' => const TextStyle(fontFamily: 'monospace'),
        _ => null,
      },
      children: node.children?.map(_span).toList(),
    );
  }
}
