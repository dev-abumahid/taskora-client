import 'package:flutter/services.dart';

typedef BlogClipboardData = ({String text, String html, String markdown});

Future<BlogClipboardData> readBlogClipboard() async => (
  text: (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '',
  html: '',
  markdown: '',
);

void Function() listenForBlogPaste(
  bool Function() isActive,
  bool Function(BlogClipboardData) onPaste,
) => () {};
