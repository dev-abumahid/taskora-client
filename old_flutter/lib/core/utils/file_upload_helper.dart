import 'dart:io';
import 'dart:developer';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:mime/mime.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_models.dart';
import 'package:service_marketplace_au_frontend/features/storage/viewmodel/storage_repository.dart';

class FileUploadHelper {
  final StorageRepository _storageRepository;

  FileUploadHelper({StorageRepository? storageRepository})
    : _storageRepository = storageRepository ?? StorageRepository();

  /// Picks a single file (image, pdf, audio, video) and uploads it to Azure Blob Storage.
  /// Returns the [UploadUrlResponse] containing the uploaded blobUrl, or null if cancelled/failed.
  Future<UploadUrlResponse?> pickAndUploadSingleFile({
    required StorageFolder folder,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
  }) async {
    final result = await FilePicker.pickFiles(
      type: type,
      allowedExtensions: allowedExtensions,
      withData: true, // Needed for Web compatibility
      withReadStream: true,
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) {
      return null;
    }

    final file = result.files.first;
    final results = await _uploadFiles([file], folder);
    return results.isNotEmpty ? results.first : null;
  }

  /// Uploads pre-loaded file bytes directly to Azure Blob Storage,
  /// skipping the FilePicker dialog entirely.
  ///
  /// Use this when you have already read the file into memory (e.g. for a
  /// local preview) and want to defer the actual network upload until the user
  /// explicitly confirms (e.g. taps "Post Request").
  Future<List<UploadUrlResponse>> uploadRawFiles({
    required List<({Uint8List bytes, String fileName})> files,
    required StorageFolder folder,
  }) async {
    if (files.isEmpty) return [];
    final filesToProcess = files.take(10).toList();

    final requests = filesToProcess.map((f) {
      final contentType =
          lookupMimeType(f.fileName) ?? 'application/octet-stream';
      return UploadFileRequest(
        folder: folder,
        fileName: f.fileName,
        contentType: contentType,
      );
    }).toList();

    final uploadUrlResponses = await _storageRepository.getUploadUrls(
      GetUploadUrlsRequest(files: requests),
    );

    final List<UploadUrlResponse> successfulUploads = [];
    for (int i = 0; i < uploadUrlResponses.length; i++) {
      final uploadInfo = uploadUrlResponses[i];
      final bytes = filesToProcess[i].bytes;
      final fileName = filesToProcess[i].fileName;
      final requestInfo = requests[i];
      try {
        final putResponse = await http.put(
          Uri.parse(uploadInfo.uploadUrl),
          headers: {
            'Content-Type': requestInfo.contentType,
            'x-ms-blob-type': 'BlockBlob',
            if (!kIsWeb) 'Content-Length': bytes.length.toString(),
          },
          body: bytes,
        );
        log('Azure PUT $fileName: ${putResponse.statusCode}');
        if (putResponse.statusCode == 200 || putResponse.statusCode == 201) {
          successfulUploads.add(
            uploadInfo.withOriginalFileName(fileName, bytes: bytes),
          );
        } else {
          debugPrint(
            'Failed to upload $fileName: status=${putResponse.statusCode} body=${putResponse.body}',
          );
        }
      } catch (e) {
        final msg = e.toString();
        if (msg.contains('Failed to fetch') || msg.contains('XMLHttpRequest')) {
          debugPrint(
            '[FileUpload] CORS ERROR uploading $fileName: '
            'The browser blocked the PUT request to Azure Blob Storage. '
            'Azure CORS must allow: origin=${Uri.base.origin}, '
            'method=PUT, headers=Content-Type,x-ms-blob-type. '
            'Original error: $e',
          );
        } else {
          debugPrint('[FileUpload] Error uploading $fileName: $e');
        }
      }
    }
    return successfulUploads;
  }

  /// Picks multiple files and uploads them to Azure Blob Storage.
  /// Returns a list of [UploadUrlResponse] for successfully uploaded files.
  Future<List<UploadUrlResponse>> pickAndUploadMultipleFiles({
    required StorageFolder folder,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
  }) async {
    final result = await FilePicker.pickFiles(
      type: type,
      allowedExtensions: allowedExtensions,
      withData: true,
      withReadStream: true,
      allowMultiple: true,
    );

    if (result == null || result.files.isEmpty) {
      return [];
    }

    return _uploadFiles(result.files, folder);
  }

  /// Internal method to handle getting SAS URLs and performing the PUT uploads
  Future<List<UploadUrlResponse>> _uploadFiles(
    List<PlatformFile> platformFiles,
    StorageFolder folder,
  ) async {
    // Azure storage allows max 10 files per request typically for our backend endpoint
    final filesToProcess = platformFiles.take(10).toList();

    // 1. Prepare upload requests
    final requests = filesToProcess.map((file) {
      final String fileName = file.name;
      String contentType = 'application/octet-stream';

      if (file.extension != null) {
        contentType = lookupMimeType(fileName) ?? contentType;
      }

      return UploadFileRequest(
        folder: folder,
        fileName: fileName,
        contentType: contentType,
      );
    }).toList();

    // 2. Get SAS upload URLs
    final uploadUrlResponses = await _storageRepository.getUploadUrls(
      GetUploadUrlsRequest(files: requests),
    );

    final List<UploadUrlResponse> successfulUploads = [];

    // 3. Upload each file directly to Azure
    for (int i = 0; i < uploadUrlResponses.length; i++) {
      final uploadInfo = uploadUrlResponses[i];
      final platformFile = filesToProcess[i];
      final requestInfo = requests[i];

      try {
        // Collect bytes eagerly so they are available for both the upload body
        // and the local preview thumbnail. On Web, platformFile.bytes is always
        // set (withData: true). On native, fall back to reading the stream or
        // file path into a Uint8List so the preview works on all platforms.
        Uint8List? bytes = platformFile.bytes;
        if (bytes == null && platformFile.readStream != null) {
          final chunks = <int>[];
          await for (final chunk in platformFile.readStream!) {
            chunks.addAll(chunk);
          }
          bytes = Uint8List.fromList(chunks);
        } else if (bytes == null && platformFile.path != null) {
          bytes = await File(platformFile.path!).readAsBytes();
        }

        if (bytes == null) {
          throw Exception('No data available for file: ${platformFile.name}');
        }

        // Use package:http for the Azure Blob PUT — it uses the browser's
        // native fetch API on web, which handles binary bodies and CORS
        // correctly. Dio's XHR adapter can silently drop Uint8List bodies.
        final putResponse = await http.put(
          Uri.parse(uploadInfo.uploadUrl),
          headers: {
            'Content-Type': requestInfo.contentType,
            'x-ms-blob-type': 'BlockBlob',
            if (!kIsWeb) 'Content-Length': bytes.length.toString(),
          },
          body: bytes,
        );

        log('Azure PUT ${platformFile.name}: ${putResponse.statusCode}');

        if (putResponse.statusCode == 200 || putResponse.statusCode == 201) {
          successfulUploads.add(
            uploadInfo.withOriginalFileName(platformFile.name, bytes: bytes),
          );
        } else {
          debugPrint(
            'Failed to upload ${platformFile.name}: status=${putResponse.statusCode} body=${putResponse.body}',
          );
        }
      } catch (e) {
        final msg = e.toString();
        if (msg.contains('Failed to fetch') || msg.contains('XMLHttpRequest')) {
          debugPrint(
            '[FileUpload] CORS ERROR uploading ${platformFile.name}: '
            'The browser blocked the PUT request to Azure Blob Storage. '
            'Azure CORS must allow: origin=${Uri.base.origin}, '
            'method=PUT, headers=Content-Type,x-ms-blob-type. '
            'Original error: $e',
          );
        } else {
          debugPrint('[FileUpload] Error uploading ${platformFile.name}: $e');
        }
      }
    }

    return successfulUploads;
  }
}
