import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/models/certification_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/models/verification_submission.dart';

final verifyApiServiceProvider = Provider<VerifyApiService>(
  (ref) => VerifyApiService(),
);

class VerifyApiService {
  // ==========================================
  // Verification Endpoints
  // ==========================================

  Future<List<VerificationSubmissionListItem>> getVerificationSubmissions({
    String? status,
    int? month,
  }) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (status != null) queryParameters['status'] = status;
      if (month != null) queryParameters['month'] = month;

      final response = await ApiClient.instance.get(
        AppEndpoints.adminVerificationSubmissions,
        queryParameters: queryParameters.isNotEmpty ? queryParameters : null,
      );
      final responseData = response.data as Map<String, dynamic>;
      final dataObj = responseData['data'];
      final List<dynamic> data = dataObj is Map<String, dynamic>
          ? (dataObj['items'] as List<dynamic>? ?? [])
          : (dataObj as List<dynamic>? ?? []);
      return data
          .map(
            (json) => VerificationSubmissionListItem.fromJson(
              json as Map<String, dynamic>,
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('VerifyApiService Error (getVerificationSubmissions): $e');
      rethrow;
    }
  }

  Future<VerificationCase> getVerificationDetails(String providerId) async {
    try {
      final endpoint = AppEndpoints.adminVerificationDetails.replaceAll(
        '{id}',
        providerId,
      );
      final response = await ApiClient.instance.get(endpoint);
      final responseData = response.data as Map<String, dynamic>;
      final data =
          responseData['data'] as Map<String, dynamic>? ?? responseData;
      return VerificationCase.fromJson(data);
    } catch (e) {
      debugPrint('VerifyApiService Error (getVerificationDetails): $e');
      rethrow;
    }
  }

  Future<VerificationStep> updateVerificationStep(
    String stepId,
    String status, {
    String? rejectionReason,
    String? rejectionNote,
  }) async {
    try {
      final endpoint = AppEndpoints.adminVerificationStep.replaceAll(
        '{stepId}',
        stepId,
      );
      final data = <String, dynamic>{'status': status};
      if (rejectionReason != null) {
        data['rejectionReason'] = rejectionReason;
      }
      if (rejectionNote != null) {
        data['rejectionNote'] = rejectionNote;
      }

      final response = await ApiClient.instance.patch(endpoint, data: data);
      final responseData = response.data as Map<String, dynamic>;
      final responseItem =
          responseData['data'] as Map<String, dynamic>? ?? responseData;
      return VerificationStep.fromJson(responseItem);
    } catch (e) {
      debugPrint('VerifyApiService Error (updateVerificationStep): $e');
      rethrow;
    }
  }

  // ==========================================
  // Certification Endpoints
  // ==========================================

  Future<List<CertificationListItem>> getCertifications({
    String? status = 'pending',
    int? month,
  }) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (status != null) queryParameters['status'] = status;
      if (month != null) queryParameters['month'] = month;

      final response = await ApiClient.instance.get(
        AppEndpoints.adminCertifications,
        queryParameters: queryParameters.isNotEmpty ? queryParameters : null,
      );
      final responseData = response.data as Map<String, dynamic>;
      final dataObj = responseData['data'];
      final List<dynamic> data = dataObj is Map<String, dynamic>
          ? (dataObj['items'] as List<dynamic>? ?? [])
          : (dataObj as List<dynamic>? ?? []);
      return data
          .map(
            (json) =>
                CertificationListItem.fromJson(json as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      debugPrint('VerifyApiService Error (getCertifications): $e');
      rethrow;
    }
  }

  Future<List<CertificationListItem>> getProviderCertifications(
    String providerId,
  ) async {
    try {
      final endpoint = AppEndpoints.adminProviderCertifications.replaceAll(
        '{id}',
        providerId,
      );
      final response = await ApiClient.instance.get(endpoint);
      final responseData = response.data as Map<String, dynamic>;
      final dataObj = responseData['data'];
      final List<dynamic> data = dataObj is Map<String, dynamic>
          ? (dataObj['items'] as List<dynamic>? ?? [])
          : (dataObj as List<dynamic>? ?? []);
      return data
          .map(
            (json) =>
                CertificationListItem.fromJson(json as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      debugPrint('VerifyApiService Error (getProviderCertifications): $e');
      rethrow;
    }
  }

  Future<CertificationDetails> getCertificationDetails(String id) async {
    try {
      final endpoint = AppEndpoints.adminCertificationDetails.replaceAll(
        '{id}',
        id,
      );
      final response = await ApiClient.instance.get(endpoint);
      final responseData = response.data as Map<String, dynamic>;
      final data =
          responseData['data'] as Map<String, dynamic>? ?? responseData;
      return CertificationDetails.fromJson(data);
    } catch (e) {
      debugPrint('VerifyApiService Error (getCertificationDetails): $e');
      rethrow;
    }
  }

  Future<CertificationDetails> updateCertificationStatus(
    String id,
    String status,
  ) async {
    try {
      final endpoint = AppEndpoints.adminCertificationDetails.replaceAll(
        '{id}',
        id,
      );
      final response = await ApiClient.instance.patch(
        endpoint,
        data: {'status': status},
      );
      final responseData = response.data as Map<String, dynamic>;
      final data =
          responseData['data'] as Map<String, dynamic>? ?? responseData;
      return CertificationDetails.fromJson(data);
    } catch (e) {
      debugPrint('VerifyApiService Error (updateCertificationStatus): $e');
      rethrow;
    }
  }
}
