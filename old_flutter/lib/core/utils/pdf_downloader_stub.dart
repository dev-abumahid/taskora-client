import 'dart:typed_data';

void downloadPdfBytes(List<int> bytes, String fileName) {
  // Safe fallback for native platforms (or handle via path_provider / share_plus)
  throw UnsupportedError('Web download is not supported on native platforms.');
}
