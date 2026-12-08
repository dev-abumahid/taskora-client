import 'package:service_marketplace_au_frontend/features/storage/viewmodel/storage_repository.dart';

/// Utility for fetching time-limited SAS read URLs for private Azure blobs.
///
/// Only required for private storage folders:
///   • verification
///   • refund-requests
///   • support
///   • warning-threads
///   • reports  (admin only)
///
/// Profile photos and job media are public — no read URL needed for those.
class FileReadHelper {
  final StorageRepository _repository;

  FileReadHelper({StorageRepository? repository})
    : _repository = repository ?? StorageRepository();

  /// Returns a time-limited SAS read URL for [blobUrl].
  ///
  /// Pass the `blobUrl` that was returned when the file was originally
  /// uploaded. The returned URL expires after a short period.
  ///
  /// Throws a [DioException] on network failure.
  Future<String> getReadUrl(String blobUrl) async {
    final response = await _repository.getReadUrl(blobUrl);
    return response.readUrl;
  }
}
