import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/model/verification_case.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/viewmodel/verification_repository.dart';

final verificationViewModelProvider =
    AsyncNotifierProvider<VerificationViewModel, void>(
      VerificationViewModel.new,
    );

class VerificationViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<VerificationCase?> getCase() async {
    try {
      return await ref.read(verificationRepositoryProvider).getCase();
    } catch (_) {
      return null;
    }
  }

  Future<AsyncValue<void>> submitBusiness({
    required String abn,
    String? fileUrl,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(verificationRepositoryProvider)
          .submitBusiness(abn: abn, fileUrl: fileUrl);
    });
    state = result;
    return result;
  }

  Future<AsyncValue<void>> submitIdentity({
    required String identityType,
    String? frontUrl,
    String? backUrl,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(verificationRepositoryProvider)
          .submitIdentity(
            identityType: identityType,
            frontUrl: frontUrl,
            backUrl: backUrl,
          );
    });
    state = result;
    return result;
  }

  Future<SelfieSession> createSelfieSession() async {
    return ref.read(verificationRepositoryProvider).createSelfieSession();
  }

  Future<AsyncValue<void>> submitRightToWork({
    required String rightToWorkStatus,
    String? citizenDocumentType,
    String? fileUrl,
    String? passportFileUrl,
    String? vevoFileUrl,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(verificationRepositoryProvider)
          .submitRightToWork(
            rightToWorkStatus: rightToWorkStatus,
            citizenDocumentType: citizenDocumentType,
            fileUrl: fileUrl,
            passportFileUrl: passportFileUrl,
            vevoFileUrl: vevoFileUrl,
          );
    });
    state = result;
    return result;
  }

  Future<AsyncValue<void>> submitPoliceCheck({
    required String policeRefNo,
    String? fileUrl,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(verificationRepositoryProvider)
          .submitPoliceCheck(policeRefNo: policeRefNo, fileUrl: fileUrl);
    });
    state = result;
    return result;
  }

  Future<AsyncValue<void>> attachFile({
    required String stepType,
    required String fileUrl,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(verificationRepositoryProvider)
          .attachFile(stepType: stepType, fileUrl: fileUrl);
    });
    state = result;
    return result;
  }
}
