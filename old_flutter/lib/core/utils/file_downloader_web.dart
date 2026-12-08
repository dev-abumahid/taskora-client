import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

void downloadFileBytes(List<int> bytes, String fileName, {String mimeType = 'text/csv'}) {
  final jsArray = Uint8List.fromList(bytes).toJS;
  final blob = web.Blob(
    [jsArray].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final url = web.URL.createObjectURL(blob);

  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = fileName;

  anchor.click();
  web.URL.revokeObjectURL(url);
}
