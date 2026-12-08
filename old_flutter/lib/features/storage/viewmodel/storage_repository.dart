import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_models.dart';

class StorageRepository {
  // ── Get pre-signed SAS upload URLs ─────────────────────────────────────────
  /// POST /api/storage/upload-url
  ///
  /// Returns one [UploadUrlResponse] per file in the same order as [request].
  /// For a single file upload, read index [0] from the result.
  Future<List<UploadUrlResponse>> getUploadUrls(
    GetUploadUrlsRequest request,
  ) async {
    final response = await ApiClient.instance.post(
      AppEndpoints.storageUploadUrl,
      data: request.toJson(),
    );
    final body = response.data as Map<String, dynamic>;
    final list = body['data'] as List<dynamic>;
    return list
        .map((e) => UploadUrlResponse.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Get SAS read URL for a private blob ────────────────────────────────────
  /// GET /api/storage/read-url?blobUrl=<blobUrl>
  ///
  /// Only required for private folders: reports (admin only), verification,
  /// refund-requests, support, warning-threads (any authenticated user).
  Future<ReadUrlResponse> getReadUrl(String blobUrl) async {
    final response = await ApiClient.instance.get(
      AppEndpoints.storageReadUrl,
      queryParameters: {'blobUrl': blobUrl},
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;
    return ReadUrlResponse.fromJson(data);
  }
}
