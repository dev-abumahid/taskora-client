import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_models.dart';
import 'package:service_marketplace_au_frontend/features/storage/viewmodel/storage_repository.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Repository provider
// ─────────────────────────────────────────────────────────────────────────────

final storageRepositoryProvider = Provider<StorageRepository>(
  (ref) => StorageRepository(),
);

// ─────────────────────────────────────────────────────────────────────────────
// State
// ─────────────────────────────────────────────────────────────────────────────

/// Holds the result of the most recent upload-URL request.
class StorageState {
  /// SAS upload URLs returned by the last [StorageViewmodel.requestUploadUrls] call.
  final List<UploadUrlResponse> uploadUrls;

  /// The SAS read URL returned by the last [StorageViewmodel.fetchReadUrl] call.
  final String? readUrl;

  const StorageState({this.uploadUrls = const [], this.readUrl});

  StorageState copyWith({
    List<UploadUrlResponse>? uploadUrls,
    String? readUrl,
  }) => StorageState(
    uploadUrls: uploadUrls ?? this.uploadUrls,
    readUrl: readUrl ?? this.readUrl,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Viewmodel
// ─────────────────────────────────────────────────────────────────────────────

final storageViewmodelProvider =
    AsyncNotifierProvider<StorageViewmodel, StorageState>(StorageViewmodel.new);

class StorageViewmodel extends AsyncNotifier<StorageState> {
  late StorageRepository _repository;

  @override
  Future<StorageState> build() async {
    _repository = ref.read(storageRepositoryProvider);
    return const StorageState();
  }

  // ── Request upload URLs ──────────────────────────────────────────────────
  /// Requests SAS upload URLs for [files] (1–10 items).
  ///
  /// After calling this, read [state.value!.uploadUrls] and PUT each file's
  /// bytes directly to [UploadUrlResponse.uploadUrl]. Persist
  /// [UploadUrlResponse.blobUrl] — you will need it for [fetchReadUrl].
  Future<void> requestUploadUrls(List<UploadFileRequest> files) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final urls = await _repository.getUploadUrls(
        GetUploadUrlsRequest(files: files),
      );
      return StorageState(uploadUrls: urls);
    });
  }

  /// Convenience method for uploading a single file.
  ///
  /// Returns the [UploadUrlResponse] for that file, or `null` on error.
  Future<UploadUrlResponse?> requestSingleUploadUrl({
    required StorageFolder folder,
    required String fileName,
    required String contentType,
  }) async {
    await requestUploadUrls([
      UploadFileRequest(
        folder: folder,
        fileName: fileName,
        contentType: contentType,
      ),
    ]);
    return state.asData?.value.uploadUrls.firstOrNull;
  }

  // ── Fetch read URL ───────────────────────────────────────────────────────
  /// Fetches a time-limited SAS read URL for [blobUrl].
  ///
  /// Only needed for private folders: reports (admin only), verification,
  /// refund-requests, support, warning-threads (any authenticated user).
  Future<String?> fetchReadUrl(String blobUrl) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await _repository.getReadUrl(blobUrl);
      return (state.asData?.value ?? const StorageState()).copyWith(
        readUrl: result.readUrl,
      );
    });
    return state.asData?.value.readUrl;
  }
}
