import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

// On non-web platforms, File is available from dart:io.
// On web, platformFile.path is always null so the File fallback is never reached.
import 'dart:io' if (dart.library.html) 'dart:html' as io_or_html;

class FilePickerUtils {
  static Future<List<PlatformFile>?> pickMultipleFiles({
    List<String>? allowedExtensions,
    FileType type = FileType.any,
  }) async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        allowMultiple: true,
        type: type,
        allowedExtensions: allowedExtensions,
        withData: true,
      );

      if (result != null) {
        List<PlatformFile> files = result.files;

        // On Desktop/Native, bytes might be null even with withData: true.
        // If path is available (non-web), read bytes manually.
        if (!kIsWeb) {
          for (int i = 0; i < files.length; i++) {
            if (files[i].bytes == null && files[i].path != null) {
              try {
                // ignore: avoid_dynamic_calls
                final ioFile = (io_or_html.File as dynamic).fromUri(
                  Uri.file(files[i].path!),
                );
                // ignore: avoid_dynamic_calls
                final bytes =
                    await (ioFile as dynamic).readAsBytes() as List<int>;
                files[i] = PlatformFile(
                  name: files[i].name,
                  size: files[i].size,
                  bytes: Uint8List.fromList(bytes),
                  readStream: files[i].readStream,
                  identifier: files[i].identifier,
                  path: files[i].path,
                );
              } catch (e) {
                debugPrint(
                  'Error reading file bytes from path: ${files[i].name}: $e',
                );
              }
            }
          }
        }
        return files;
      }
      return null;
    } catch (e) {
      debugPrint('Error picking files: $e');
      return null;
    }
  }

  static Future<PlatformFile?> pickSingleFile({
    List<String>? allowedExtensions,
    FileType type = FileType.any,
  }) async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: type,
        allowedExtensions: allowedExtensions,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        var file = result.files.first;

        // On Desktop/Native, bytes might be null even with withData: true.
        // If path is available (non-web), read bytes manually.
        if (!kIsWeb && file.bytes == null && file.path != null) {
          try {
            // ignore: avoid_dynamic_calls
            final ioFile = (io_or_html.File as dynamic).fromUri(
              Uri.file(file.path!),
            );
            // ignore: avoid_dynamic_calls
            final bytes = await (ioFile as dynamic).readAsBytes() as List<int>;
            file = PlatformFile(
              name: file.name,
              size: file.size,
              bytes: Uint8List.fromList(bytes),
              readStream: file.readStream,
              identifier: file.identifier,
              path: file.path,
            );
          } catch (e) {
            debugPrint('Error reading file bytes from path: $e');
          }
        }

        return file;
      }
      return null;
    } catch (e, stackTrace) {
      debugPrint('Error picking file: $e\n$stackTrace');
      return null;
    }
  }

  // Helper method to get file size in readable format
  static String getFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = (math.log(bytes) / math.log(1024)).floor();
    return '${(bytes / math.pow(1024, i)).toStringAsFixed(2)} ${suffixes[i]}';
  }
}
