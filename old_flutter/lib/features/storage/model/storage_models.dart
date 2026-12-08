import 'dart:typed_data';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Upload request
// ─────────────────────────────────────────────────────────────────────────────

/// Describes a single file for which an upload URL is requested.
class UploadFileRequest {
  final StorageFolder folder;
  final String fileName;
  final String contentType;

  const UploadFileRequest({
    required this.folder,
    required this.fileName,
    required this.contentType,
  });

  Map<String, dynamic> toJson() => {
    'folder': folder.value,
    'fileName': fileName,
    'contentType': contentType,
  };
}

/// Body for POST /api/storage/upload-url (1–10 files).
class GetUploadUrlsRequest {
  final List<UploadFileRequest> files;

  const GetUploadUrlsRequest({required this.files})
    : assert(
        files.length >= 1 && files.length <= 10,
        'files must contain between 1 and 10 items',
      );

  Map<String, dynamic> toJson() => {
    'files': files.map((f) => f.toJson()).toList(),
  };
}

// ─────────────────────────────────────────────────────────────────────────────
// Upload response
// ─────────────────────────────────────────────────────────────────────────────

/// One item from the 201 response array of POST /api/storage/upload-url.
class UploadUrlResponse {
  /// Pre-signed SAS URL — PUT the file bytes directly to this URL.
  final String uploadUrl;

  /// Permanent blob URL — store this to later request a read URL.
  final String blobUrl;

  /// Blob name within the container.
  final String blobName;

  /// Original file name selected by the user — populated client-side only,
  /// not present in the API response JSON.
  final String? originalFileName;

  /// Raw file bytes — populated client-side for instant preview (not in API).
  final Uint8List? bytes;

  const UploadUrlResponse({
    required this.uploadUrl,
    required this.blobUrl,
    required this.blobName,
    this.originalFileName,
    this.bytes,
  });

  factory UploadUrlResponse.fromJson(Map<String, dynamic> json) =>
      UploadUrlResponse(
        uploadUrl: json['uploadUrl'] as String? ?? '',
        blobUrl: json['blobUrl'] as String? ?? '',
        blobName: json['blobName'] as String? ?? '',
      );

  /// Returns a copy with [originalFileName] and optionally [bytes] set.
  UploadUrlResponse withOriginalFileName(String name, {Uint8List? bytes}) =>
      UploadUrlResponse(
        uploadUrl: uploadUrl,
        blobUrl: blobUrl,
        blobName: blobName,
        originalFileName: name,
        bytes: bytes,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Read-URL response
// ─────────────────────────────────────────────────────────────────────────────

/// Response for GET /api/storage/read-url.
class ReadUrlResponse {
  /// Time-limited SAS read URL for the private blob.
  final String readUrl;

  const ReadUrlResponse({required this.readUrl});

  factory ReadUrlResponse.fromJson(Map<String, dynamic> json) =>
      ReadUrlResponse(readUrl: json['readUrl'] as String? ?? '');
}
