import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:markdown_quill/markdown_quill.dart';
import 'package:service_marketplace_au_frontend/features/blog/view/blog_content.dart';

import 'blog_clipboard.dart';
import 'blog_html_paste.dart';

bool pasteBlogBody(
  QuillController controller,
  BlogClipboardData data, {
  bool handlePlainText = true,
}) {
  if (controller.readOnly || !controller.selection.isValid) return false;
  final original = data.text.replaceAll(RegExp(r'\r\n?'), '\n');
  final decoded = _jsonArticle(original);
  final start = controller.selection.start;
  final end = controller.selection.end;
  if (decoded == null &&
      data.html.isEmpty &&
      data.markdown.isEmpty &&
      original.isNotEmpty &&
      original == controller.pastePlainText &&
      controller.pasteDelta.isNotEmpty) {
    _insertFragment(controller, controller.pasteDelta, start, end);
    return true;
  }

  final text = decoded ?? original;
  Delta? formatted;
  if (data.markdown.isNotEmpty) {
    formatted = _markdownFragment(
      _jsonArticle(data.markdown) ?? data.markdown,
      explicit: true,
    );
  }
  if (formatted == null && decoded != null) {
    formatted = _markdownFragment(decoded, explicit: true);
  }
  if (formatted == null && data.html.isNotEmpty) {
    try {
      final clip = parseBlogHtmlPaste(data.html);
      final source = clip.source;
      if (source != null) {
        final json = _jsonArticle(source);
        if (json != null ||
            RegExp(
              r'^(?: {0,3}#{1,6}\s| {0,3}[-*+] \[[ xX]\]| {0,3}`{3,}(?:markdown|md)\s*$)',
              multiLine: true,
            ).hasMatch(source)) {
          formatted = _markdownFragment(json ?? source, explicit: true);
        }
      }
      final rich = _articleStyles(clip.delta);
      if (formatted == null && (_hasFormatting(rich) || text.isEmpty)) {
        formatted = rich;
      }
    } on Object {
      // A clipboard fragment can be incomplete. Its text is still usable.
    }
  }
  formatted ??= _markdownFragment(text);

  if (formatted == null || formatted.isEmpty) {
    final plain = text.isNotEmpty ? text : data.markdown;
    if (!handlePlainText || plain.isEmpty) return false;
    controller.replaceText(
      start,
      end - start,
      plain,
      TextSelection.collapsed(offset: start + plain.length),
    );
    return true;
  }

  // Both converters return a complete document. Discard its artificial final
  // paragraph when inserting a fragment into the middle of an existing line.
  final last = formatted.last;
  if (last.isPlain && last.data is String) {
    final tail = last.data as String;
    final newlines = RegExp(r'\n+$').firstMatch(tail);
    if (newlines != null) {
      formatted = formatted.slice(
        0,
        _length(formatted) - newlines.group(0)!.length,
      );
    }
  }
  if (formatted.isEmpty) return false;
  // A heading or list pasted halfway through a paragraph starts its own line.
  if (start > 0 && controller.document.getPlainText(start - 1, 1) != '\n') {
    final firstBreak = formatted.operations
        .where((op) => op.data is String && (op.data as String).contains('\n'))
        .firstOrNull;
    if (firstBreak != null && !firstBreak.isPlain) {
      formatted = (Delta()..insert('\n')).concat(formatted);
    }
  }
  final endsInBlock =
      formatted.last.data is String &&
      (formatted.last.data as String).endsWith('\n') &&
      !formatted.last.isPlain;
  // A Quill block style belongs to the newline. Reuse the destination line
  // ending so pasting a list or heading into an empty body adds no blank line.
  final replaceNewline =
      endsInBlock && controller.document.getPlainText(end, 1) == '\n';
  _insertFragment(controller, formatted, start, replaceNewline ? end + 1 : end);
  return true;
}

int _length(Delta delta) =>
    delta.operations.fold(0, (sum, op) => sum + op.length!);

void _insertFragment(
  QuillController controller,
  Delta delta,
  int start,
  int end,
) {
  controller.replaceText(start, end - start, delta, null);
  final caret = (start + _length(delta)).clamp(
    0,
    controller.document.length - 1,
  );
  controller.updateSelection(
    TextSelection.collapsed(offset: caret),
    ChangeSource.local,
  );
}

bool _hasFormatting(Delta delta) =>
    delta.operations.any((op) => !op.isPlain || op.data is! String);

/// Recognise an article copied directly out of the JSON file. Only decode a
/// bare string interior when there is evidence of JSON-escaped article lines.
/// Normal prose, paths, and code containing literal backslashes stay literal.
String? _jsonArticle(String source) {
  final value = source.trim();
  if (value.isEmpty) return null;
  try {
    if (value.startsWith('{')) {
      final object = jsonDecode(value);
      if (object is Map && object['description'] is String) {
        return object['description'] as String;
      }
    } else if (RegExp(r'^"description"\s*:').hasMatch(value)) {
      final field = value.replaceFirst(RegExp(r',\s*$'), '');
      final object = jsonDecode('{$field}') as Map;
      return object['description'] is String
          ? object['description'] as String
          : null;
    } else if (!value.contains('\n')) {
      final literal = value.endsWith('",')
          ? value.substring(0, value.length - 1)
          : value;
      final quoted = literal.startsWith('"') && literal.endsWith('"');
      final prose = value.replaceAll(RegExp(r'(`+).*?\1'), '');
      if ((quoted && value.contains(r'\n')) ||
          RegExp(
            r'\\(?:r\\)?n(?:\\(?:r\\)?n|[ \t]*(?:#{1,6} |[-*+] |\d+\. |>|\x60{3}))',
          ).hasMatch(prose)) {
        if (quoted) return jsonDecode(literal) as String;
        // Copying from a previously pasted draft may have already turned
        // escaped quotes into real quotation marks. Leave other escapes to
        // the JSON decoder, including backslashes in code and filenames.
        final interior = value.replaceAllMapped(
          RegExp(r'\\.|"'),
          (m) => m[0] == '"' ? r'\"' : m[0]!,
        );
        return jsonDecode('"$interior"') as String;
      }
    }
  } on FormatException {
    // Other JSON and partial code snippets are valid literal article text.
  }
  return null;
}

Delta? _markdownFragment(String source, {bool explicit = false}) {
  if (source.trim().isEmpty) return null;
  final wrapped = RegExp(
    r'^\s*(`{3,}|~{3,})(?:markdown|md)[^\S\n]*\r?\n([\s\S]*?)\r?\n\1\s*$',
    caseSensitive: false,
  ).firstMatch(source);
  final inner = wrapped?.group(2);
  final markdown =
      inner != null &&
          !RegExp(
            r'^ {0,3}(`{3,}|~{3,})[ \t]*\r?$',
            multiLine: true,
          ).allMatches(inner).any((m) => m[1]!.startsWith(wrapped![1]!))
      ? inner
      : source;
  try {
    if (RegExp(
      r'^\s*<(?:p|div|h[1-6]|ul|ol|table|blockquote|pre|article|section)(?:\s|>)',
      caseSensitive: false,
    ).hasMatch(markdown)) {
      return _articleStyles(parseBlogHtmlPaste(markdown).delta);
    }
    final delta = _articleStyles(blogMarkdownDelta(_listMarkers(markdown)));
    if (explicit || _hasFormatting(delta) || markdown != source) return delta;
  } on Object {
    // Preserve the literal source if conversion fails.
  }
  return null;
}

String _listMarkers(String source) {
  // Text-only clipboards often expose the glyph drawn beside each list item.
  final marker = RegExp(
    r'^( {0,3})(?:(?:[-*+] |[•◦▪] )?(☐|☑|☒|✅|\[[ xX]\])|([•◦▪]))\s+',
  );
  final fence = RegExp(r'^ {0,3}(`{3,}|~{3,})(.*)$');
  String? openFence;
  return source
      .split('\n')
      .map((line) {
        final match = fence.firstMatch(line);
        if (match != null) {
          final run = match[1]!;
          if (openFence == null) {
            openFence = run;
          } else if (run.startsWith(openFence!) && match[2]!.trim().isEmpty) {
            openFence = null;
          }
          return line;
        }
        if (openFence != null) return line;
        return line.replaceFirstMapped(marker, (m) {
          final task = m[2];
          final prefix = task == null
              ? '- '
              : (task == '☐' || task == '[ ]')
              ? '- [ ] '
              : '- [x] ';
          return '${m[1]}$prefix';
        });
      })
      .join('\n');
}

Delta _articleStyles(Delta source) {
  const styles = {
    'header',
    'list',
    'indent',
    'blockquote',
    'code-block',
    'x-md-codeblock-lang',
    'code',
    'bold',
    'italic',
    'strike',
  };
  final result = Delta();
  for (final op in source.operations) {
    final data = op.data;
    if (data is Map &&
        !data.containsKey('divider') &&
        !data.containsKey(EmbeddableTable.tableType) &&
        !_articleUrl(data['image'])) {
      continue;
    }
    final attrs = Map<String, dynamic>.of(op.attributes ?? {})
      ..removeWhere(
        (key, value) =>
            !styles.contains(key) &&
            !(key == 'link' && _articleUrl(value, allowEmail: true)),
      );
    result.insert(data, attrs.isEmpty ? null : attrs);
  }
  return result;
}

bool _articleUrl(Object? value, {bool allowEmail = false}) {
  if (value is! String) return false;
  final uri = Uri.tryParse(value);
  return uri != null &&
      ((uri.host.isNotEmpty &&
              (uri.isScheme('https') || uri.isScheme('http'))) ||
          (allowEmail && uri.isScheme('mailto')));
}
