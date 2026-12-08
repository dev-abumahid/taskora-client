import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/model/verification_case.dart';

final verificationRepositoryProvider = Provider<VerificationRepository>(
  (ref) => VerificationRepository(),
);

class VerificationRepository {
  /// Unwraps the standard { success, data: {...} } API envelope.
  static Map<String, dynamic> _unwrap(dynamic responseData) {
    final body = responseData as Map<String, dynamic>;
    return body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;
  }

  /// GET /api/verification-docs/case
  /// Returns null if no case exists (404).
  Future<VerificationCase?> getCase() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.verificationCase,
      );
      return VerificationCase.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      debugPrint('VerificationRepository.getCase error: $e');
      rethrow;
    } catch (e) {
      debugPrint('VerificationRepository.getCase error: $e');
      rethrow;
    }
  }

  /// POST /api/verification-docs/case/steps/business
  Future<VerificationStep> submitBusiness({
    required String abn,
    String? fileUrl,
  }) async {
    final response = await ApiClient.instance.post(
      AppEndpoints.verificationStepBusiness,
      data: {'abn': abn, if (fileUrl != null) 'fileUrl': fileUrl},
    );
    return VerificationStep.fromJson(_unwrap(response.data));
  }

  /// POST /api/verification-docs/case/steps/identity
  Future<VerificationStep> submitIdentity({
    required String identityType,
    String? frontUrl,
    String? backUrl,
  }) async {
    final response = await ApiClient.instance.post(
      AppEndpoints.verificationStepIdentity,
      data: {
        'identityType': identityType,
        if (frontUrl != null) 'frontUrl': frontUrl,
        if (backUrl != null) 'backUrl': backUrl,
      },
    );
    return VerificationStep.fromJson(_unwrap(response.data));
  }

  /// POST /api/verification-docs/case/steps/selfie
  /// Returns {sessionUrl} from Didit.
  Future<SelfieSession> createSelfieSession() async {
    final response = await ApiClient.instance.post(
      AppEndpoints.verificationStepSelfie,
    );
    return SelfieSession.fromJson(_unwrap(response.data));
  }

  /// POST /api/verification-docs/case/steps/right-to-work
  Future<VerificationStep> submitRightToWork({
    required String rightToWorkStatus,
    String? citizenDocumentType,
    String? fileUrl,
    String? passportFileUrl,
    String? vevoFileUrl,
  }) async {
    final response = await ApiClient.instance.post(
      AppEndpoints.verificationStepRightToWork,
      data: {
        'rightToWorkStatus': rightToWorkStatus,
        if (citizenDocumentType != null)
          'citizenDocumentType': citizenDocumentType,
        if (fileUrl != null) 'fileUrl': fileUrl,
        if (passportFileUrl != null) 'passportFileUrl': passportFileUrl,
        if (vevoFileUrl != null) 'vevoFileUrl': vevoFileUrl,
      },
    );
    return VerificationStep.fromJson(_unwrap(response.data));
  }

  /// POST /api/verification-docs/case/steps/police-check
  Future<VerificationStep> submitPoliceCheck({
    required String policeRefNo,
    String? fileUrl,
  }) async {
    final response = await ApiClient.instance.post(
      AppEndpoints.verificationStepPoliceCheck,
      data: {
        'policeRefNo': policeRefNo,
        if (fileUrl != null) 'fileUrl': fileUrl,
      },
    );
    return VerificationStep.fromJson(_unwrap(response.data));
  }

  /// POST /api/verification-docs/case/steps/{stepType}/files
  Future<VerificationStep> attachFile({
    required String stepType,
    required String fileUrl,
  }) async {
    final endpoint = AppEndpoints.verificationStepFile.replaceFirst(
      '{stepType}',
      stepType,
    );
    final response = await ApiClient.instance.post(
      endpoint,
      data: {'url': fileUrl},
    );
    return VerificationStep.fromJson(_unwrap(response.data));
  }
}
