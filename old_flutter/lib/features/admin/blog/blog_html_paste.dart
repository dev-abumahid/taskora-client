import 'package:flutter_quill/quill_delta.dart';
import 'package:html/dom.dart' as html;
import 'package:html/parser.dart' as parser;
import 'package:markdown/markdown.dart' as md;
import 'package:service_marketplace_au_frontend/features/blog/view/blog_markdown.dart';

/// Read the rendered structure, including the state of each individual task.
/// Inline colours and fonts from the source do not become article styles.
({Delta delta, String? source}) parseBlogHtmlPaste(String fragment) {
  final dom = parser.parse(fragment);
  for (final el in dom.querySelectorAll(
    'script, style, button, noscript, [hidden], [aria-hidden="true"]',
  )) {
    el.remove();
  }
  final blocks = _paragraphs(_children(dom.body!));
  String? source;
  final block = blocks.length == 1 ? blocks.single : null;
  if (block is md.Element) {
    if (block.tag == 'pre') {
      final code = block.children!.first as md.Element;
      final language = code.attributes['class'] ?? '';
      if (!language.contains('language-') ||
          RegExp(r'\blanguage-(?:markdown|md|json)\b').hasMatch(language)) {
        source = code.textContent;
      }
    } else if (block.tag == 'p') {
      source = block.textContent;
    }
  }
  return (delta: blogNodesDelta(blocks), source: source);
}

List<md.Node> _children(html.Element e) => e.nodes.expand(_convert).toList();

const _blocks = {
  'p',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
  'ul',
  'ol',
  'blockquote',
  'pre',
  'hr',
  'table',
};

/// Browsers use both divs and bare inline siblings for paragraphs. Ignore
/// indentation between blocks while keeping spaces between inline marks.
List<md.Node> _paragraphs(List<md.Node> nodes) {
  final blocks = <md.Node>[];
  var inline = <md.Node>[];
  void flush() {
    if (inline.any((n) => n is! md.Text || n.textContent.trim().isNotEmpty)) {
      blocks.add(md.Element('p', inline));
    }
    inline = [];
  }

  for (final n in nodes) {
    if (n is md.Element && _blocks.contains(n.tag)) {
      flush();
      blocks.add(n);
    } else {
      inline.add(n);
    }
  }
  flush();
  return blocks;
}

Iterable<md.Node> _convert(html.Node node) sync* {
  if (node is html.Text) {
    yield md.Text(node.data.replaceAll(RegExp(r'[ \n\r\t\f]+'), ' '));
    return;
  }
  if (node is! html.Element) return;
  final tag = node.localName!;
  final attrs = node.attributes;
  if (tag == 'pre') {
    final code = node.querySelector('code');
    final literal = md.Element.text('code', (code ?? node).text);
    literal.attributes['class'] = code?.className ?? node.className;
    yield md.Element('pre', [literal]);
    return;
  }
  if (tag == 'input' || attrs['role'] == 'checkbox') {
    if (attrs['type'] == 'checkbox' || attrs['role'] == 'checkbox') {
      yield _checkbox(
        attrs.containsKey('checked') || attrs['aria-checked'] == 'true',
      );
    }
    return;
  }
  var children = _children(node);
  if (tag == 'ul' || tag == 'ol') {
    // Some editors use a single <ol> and mark each li with its own list type.
    var group = <md.Node>[];
    var listTag = tag;
    for (final item in children.whereType<md.Element>().where(
      (c) => c.tag == 'li',
    )) {
      final kind = item.attributes.remove('data-list');
      final type = switch (kind) {
        'ordered' => 'ol',
        'bullet' || 'checked' || 'unchecked' => 'ul',
        _ => tag,
      };
      if (type != listTag && group.isNotEmpty) {
        yield md.Element(listTag, group);
        group = [];
      }
      listTag = type;
      group.add(item);
    }
    if (group.isNotEmpty) yield md.Element(listTag, group);
    return;
  }
  if (tag == 'li') {
    bool boundary(int i) =>
        i < 0 ||
        i >= children.length ||
        (children[i] is md.Element &&
            _blocks.contains((children[i] as md.Element).tag));
    for (var i = 0; i < children.length; i++) {
      final n = children[i];
      if (n is! md.Text) continue;
      var value = n.text;
      if (boundary(i - 1)) value = value.trimLeft();
      if (boundary(i + 1)) value = value.trimRight();
      children[i] = md.Text(value);
    }
    children.removeWhere((n) => n is md.Text && n.text.isEmpty);
    // TipTap and other editors wrap the checkbox and the label separately.
    final marker = _takeCheckbox(children);
    final state = attrs['data-checked'] ?? attrs['data-list'];
    final task =
        marker ??
        switch (state) {
          'checked' || 'true' => _checkbox(true),
          'unchecked' || 'false' => _checkbox(false),
          _ => null,
        };
    final item = md.Element('li', [?task, ...children]);
    if (task != null) item.attributes['class'] = 'task-list-item';
    if (attrs['data-list'] case final String kind) {
      item.attributes['data-list'] = kind;
    }
    yield item;
    return;
  }
  if (tag == 'blockquote' ||
      tag == 'div' ||
      tag == 'article' ||
      tag == 'section' ||
      tag == 'main' ||
      tag == 'body') {
    children = _paragraphs(children);
    if (tag == 'blockquote') {
      yield md.Element(tag, children);
    } else {
      yield* children;
    }
    return;
  }
  if (tag == 'img' || tag == 'br' || tag == 'hr') {
    final el = md.Element.empty(tag);
    if (tag == 'img') el.attributes['src'] = attrs['src'] ?? '';
    yield el;
    return;
  }
  if (_blocks.contains(tag) ||
      const {'thead', 'tbody', 'tfoot', 'tr', 'td', 'th'}.contains(tag)) {
    if (const {'table', 'thead', 'tbody', 'tfoot', 'tr'}.contains(tag)) {
      children = children.whereType<md.Element>().toList();
    } else {
      children = _inlineStyles(tag, attrs['style'], children);
    }
    final el = md.Element(tag, children);
    final align =
        attrs['align'] ??
        RegExp(
          r'text-align:\s*(left|right|center)',
        ).firstMatch(attrs['style'] ?? '')?.group(1);
    if (align != null) el.attributes['align'] = align;
    yield el;
    return;
  }
  if (tag == 'a' && attrs.containsKey('href')) {
    children = [md.Element('a', children)..attributes['href'] = attrs['href']!];
  }
  yield* _inlineStyles(tag, attrs['style'], children);
}

List<md.Node> _inlineStyles(String tag, String? css, List<md.Node> children) {
  final style = (css ?? '').toLowerCase();
  final weight = RegExp(r'font-weight:\s*([\w-]+)').firstMatch(style)?.group(1);
  final bold = weight == null
      ? tag == 'b' || tag == 'strong'
      : weight == 'bold' || (int.tryParse(weight) ?? 0) >= 600;
  for (final mark in [
    if (bold) 'strong',
    if (tag == 'em' ||
        tag == 'i' ||
        RegExp(r'font-style:\s*(italic|oblique)').hasMatch(style))
      'em',
    if (tag == 'del' ||
        tag == 's' ||
        tag == 'strike' ||
        style.contains('line-through'))
      'del',
    if (tag == 'code') 'code',
  ]) {
    children = [md.Element(mark, children)];
  }
  return children;
}

md.Element _checkbox(bool checked) => md.Element.withTag('input')
  ..attributes['type'] = 'checkbox'
  ..attributes.addAll({if (checked) 'checked': 'true'});

md.Element? _takeCheckbox(List<md.Node> nodes) {
  for (var i = 0; i < nodes.length; i++) {
    final n = nodes[i];
    if (n is! md.Element) continue;
    if (n.tag == 'input') {
      nodes.removeAt(i);
      return n;
    }
    if (n.tag == 'ul' || n.tag == 'ol' || n.children == null) continue;
    final marker = _takeCheckbox(n.children!);
    if (marker != null) return marker;
  }
  return null;
}
