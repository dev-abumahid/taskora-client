import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/data/verify_api_service.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/models/verification_submission.dart';

final verificationListViewModelProvider =
    AsyncNotifierProvider<
      VerificationListViewModel,
      List<VerificationSubmissionListItem>
    >(VerificationListViewModel.new);

class VerificationListViewModel
    extends AsyncNotifier<List<VerificationSubmissionListItem>> {
  String? _statusFilter =
      'pending'; // e.g. 'pending', 'submitted', 'approved', 'rejected'
  int? _monthFilter; // 1-12

  String? get statusFilter => _statusFilter;
  int? get monthFilter => _monthFilter;

  @override
  Future<List<VerificationSubmissionListItem>> build() async {
    return fetchSubmissions();
  }

  Future<List<VerificationSubmissionListItem>> fetchSubmissions() async {
    final api = ref.read(verifyApiServiceProvider);
    return await api.getVerificationSubmissions(
      status: _statusFilter,
      month: _monthFilter,
    );
  }

  Future<void> updateFilter({String? status, int? month}) async {
    if (status != null) _statusFilter = status;
    if (month != null) _monthFilter = month;
    if (month == -1) _monthFilter = null; // Use -1 to clear the month filter

    state = const AsyncLoading();
    state = await AsyncValue.guard(() => fetchSubmissions());
  }
}

final verificationDetailsViewModelProvider =
    FutureProvider.family<VerificationCase?, String>((ref, providerId) async {
      final api = ref.read(verifyApiServiceProvider);
      return await api.getVerificationDetails(providerId);
    });

final verificationUpdateServiceProvider = Provider(
  (ref) => VerificationUpdateService(ref),
);

class VerificationUpdateService {
  final Ref ref;

  VerificationUpdateService(this.ref);

  Future<void> updateStepStatus(
    String providerId,
    String stepId,
    String status, {
    String? rejectionReason,
    String? rejectionNote,
  }) async {
    final api = ref.read(verifyApiServiceProvider);

    try {
      await api.updateVerificationStep(
        stepId,
        status,
        rejectionReason: rejectionReason,
        rejectionNote: rejectionNote,
      );

      // Invalidate the provider so it refetches the latest state
      ref.invalidate(verificationDetailsViewModelProvider(providerId));

      // Optionally also invalidate the list if the overall status might change
      ref.invalidate(verificationListViewModelProvider);
    } catch (e, st) {
      debugPrint('Failed to update step status: $e');
      rethrow;
    }
  }
}
