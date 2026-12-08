import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:markdown_quill/markdown_quill.dart';

Delta blogMarkdownDelta(String body) =>
    _converter(_BlogMarkdown()).convert(body);

/// Both clipboard HTML and Markdown go through the same Quill block mapping.
Delta blogNodesDelta(List<md.Node> nodes) =>
    _converter(_BlogMarkdown(nodes: nodes)).convert('');

MarkdownToDelta _converter(md.Document document) => MarkdownToDelta(
  markdownDocument: document,
  customElementToBlockAttribute: {
    'h4': (_) => [Attribute.h4],
    'h5': (_) => [Attribute.h5],
    'h6': (_) => [Attribute.h6],
  },
  customElementToEmbeddable: {
    EmbeddableTable.tableType: EmbeddableTable.fromMdSyntax,
  },
);

String blogDeltaToMarkdown(Delta delta) => _ArticleEncoder().convert(delta);

class _ArticleEncoder extends DeltaToMarkdown {
  _ArticleEncoder()
    : super(
        customEmbedHandlers: {
          EmbeddableTable.tableType: EmbeddableTable.toMdSyntax,
        },
        customTextAttrsHandlers: {
          Attribute.inlineCode.key: CustomAttributeHandler(
            beforeContent: (_, node, out) {
              if (node.previous?.style.containsKey(Attribute.inlineCode.key) !=
                  true) {
                final run = _codeRun(node);
                out.write('${run.fence}${run.padding}');
              }
            },
            afterContent: (_, node, out) {
              if (node.next?.style.containsKey(Attribute.inlineCode.key) !=
                  true) {
                final run = _codeRun(node);
                out.write('${run.padding}${run.fence}');
              }
            },
          ),
        },
      );

  static ({String fence, String padding}) _codeRun(Node node) {
    var first = node;
    while (first.previous?.style.containsKey(Attribute.inlineCode.key) ==
        true) {
      first = first.previous!;
    }
    final contents = StringBuffer();
    for (
      Node? item = first;
      item is QuillText && item.style.containsKey(Attribute.inlineCode.key);
      item = item.next
    ) {
      contents.write(item.value);
    }
    final value = contents.toString();
    final pad =
        value.startsWith('`') ||
        value.endsWith('`') ||
        (value.startsWith(' ') &&
            value.endsWith(' ') &&
            value.trim().isNotEmpty);
    final width = RegExp(r'`+')
        .allMatches(value)
        .fold(1, (n, m) => m[0]!.length >= n ? m[0]!.length + 1 : n);
    return (fence: '`' * width, padding: pad ? ' ' : '');
  }

  @override
  StringSink visitBlock(Block block, [StringSink? output]) {
    if (block.style.containsKey(Attribute.codeBlock.key)) {
      final text = block.toPlainText();
      final collisions = RegExp(
        r'^ {0,3}(`{3,})',
        multiLine: true,
      ).allMatches(text);
      if (collisions.isNotEmpty) {
        final width = collisions.fold(
          3,
          (n, m) => m[1]!.length >= n ? m[1]!.length + 1 : n,
        );
        final fence = '`' * width;
        final language =
            block
                .children
                .first
                .style
                .attributes['x-md-codeblock-lang']
                ?.value ??
            '';
        final out = output ?? StringBuffer();
        out.writeln('$fence$language');
        out.write(text);
        out.writeln(fence);
        return out;
      }
    }
    return super.visitBlock(block, output);
  }

  @override
  StringSink visitLine(Line line, [StringSink? output]) {
    final out = super.visitLine(line, output);
    // A plain paragraph immediately following a Markdown quote is parsed as
    // a continuation of the quote unless there is a blank line between them.
    if (line.style.containsKey(Attribute.blockQuote.key) &&
        line.nextLine?.style.containsKey(Attribute.blockQuote.key) != true) {
      out.writeln();
    }
    return out;
  }
}

class _BlogMarkdown extends md.Document {
  _BlogMarkdown({this.nodes})
    : super(encodeHtml: false, extensionSet: md.ExtensionSet.gitHubFlavored);

  final List<md.Node>? nodes;

  @override
  List<md.Node> parseLines(List<String> lines) =>
      (nodes ?? super.parseLines(lines)).map(_prepare).toList();

  md.Node _prepare(md.Node node) {
    if (node is! md.Element) return node;
    if (node.tag == 'table') {
      final rows = blogTableRows(node);
      if (rows.isEmpty || rows.first.isEmpty) return md.Text(node.textContent);
      final width = rows.fold(
        0,
        (w, cells) => w > cells.length ? w : cells.length,
      );
      String row(Iterable<String> cells) => '| ${cells.join(' | ')} |';
      String cell(md.Element element) {
        final contents = blogNodesDelta([
          md.Element('p', element.children ?? []),
        ]);
        return blogDeltaToMarkdown(
          contents,
        ).trim().replaceAll('|', r'\|').replaceAll(RegExp(r'\s*\n\s*'), ' ');
      }

      String dataRow(List<md.Element> cells) => row(
        List.generate(width, (i) => i < cells.length ? cell(cells[i]) : ''),
      );
      final markdown = [
        dataRow(rows.first),
        row(
          List.generate(
            width,
            (i) => switch (rows.first.elementAtOrNull(i)?.attributes['align']) {
              'left' => ':---',
              'right' => '---:',
              'center' => ':---:',
              _ => '---',
            },
          ),
        ),
        ...rows.skip(1).map(dataRow),
      ].join('\n');
      return md.Element.empty(EmbeddableTable.tableType)
        ..attributes['data'] = markdown;
    }
    final children = node.children;
    if (children == null) return node;
    if (node.tag == 'blockquote') {
      // The visitor joins adjacent nested paragraphs unless it sees a quoted
      // line ending. Retain the boundary of each paragraph in a copied quote.
      for (var i = children.length - 1; i > 0; i--) {
        if (children[i] is md.Element && children[i - 1] is md.Element) {
          children.insert(i, md.Text('\n\n'));
        }
      }
    }
    // Loose task lists put the checkbox inside a paragraph. Quill reads it
    // from the list item itself and stores its state on the line ending.
    final first = children.firstOrNull;
    if (node.tag == 'li' && first is md.Element && first.tag == 'p') {
      final input = first.children?.firstOrNull;
      if (input is md.Element && input.tag == 'input') {
        first.children!.removeAt(0);
        children.insert(0, input);
      }
    }
    for (var i = 0; i < children.length; i++) {
      children[i] = _prepare(children[i]);
    }
    return node;
  }
}

List<List<md.Element>> blogTableRows(md.Element table) => [
  for (final section
      in table.children?.whereType<md.Element>() ?? <md.Element>[])
    for (final row
        in section.tag == 'tr'
            ? [section]
            : section.children?.whereType<md.Element>() ?? <md.Element>[])
      if (row.tag == 'tr')
        (row.children ?? [])
            .whereType<md.Element>()
            .where((c) => c.tag == 'td' || c.tag == 'th')
            .toList(),
];
