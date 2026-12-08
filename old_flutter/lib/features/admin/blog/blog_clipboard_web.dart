import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'blog_clipboard.dart' as fallback;

// Read the clipboard carried by the user's paste gesture. This also works
// in browsers that restrict programmatic navigator.clipboard.read().
void Function() listenForBlogPaste(
  bool Function() isActive,
  bool Function(fallback.BlogClipboardData) onPaste,
) {
  final listener = ((web.ClipboardEvent event) {
    if (!isActive() || event.defaultPrevented) return;
    final data = event.clipboardData;
    if (data == null) return;
    if (onPaste((
      text: data.getData('text/plain'),
      html: data.getData('text/html'),
      markdown: data.getData('text/markdown'),
    ))) {
      event.preventDefault();
      event.stopImmediatePropagation();
    }
  }).toJS;
  web.window.addEventListener('paste', listener, true.toJS);
  return () => web.window.removeEventListener('paste', listener, true.toJS);
}

// Flutter's own Paste menu action has no browser ClipboardEvent.
Future<fallback.BlogClipboardData> readBlogClipboard() async {
  try {
    final items = (await web.window.navigator.clipboard.read().toDart).toDart;
    for (final item in items) {
      final types = item.types.toDart.map((type) => type.toDart).toSet();
      if (types.intersection(const {
        'text/plain',
        'text/html',
        'text/markdown',
      }).isEmpty) {
        continue;
      }
      Future<String> read(String type) async {
        if (!types.contains(type)) return '';
        try {
          final blob = await item.getType(type).toDart;
          return (await blob.text().toDart).toDart;
        } catch (_) {
          // A browser can advertise a type but deny access to just that type.
          return '';
        }
      }

      final data = (
        text: await read('text/plain'),
        html: await read('text/html'),
        markdown: await read('text/markdown'),
      );
      if (data.text.isNotEmpty ||
          data.html.isNotEmpty ||
          data.markdown.isNotEmpty) {
        return data;
      }
    }
  } catch (_) {
    // Some browsers expose only the plain-text clipboard API.
  }
  return fallback.readBlogClipboard();
}
