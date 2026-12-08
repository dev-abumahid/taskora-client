import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/data/verify_api_service.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/models/certification_model.dart';

final certificationListViewModelProvider =
    AsyncNotifierProvider<
      CertificationListViewModel,
      List<CertificationListItem>
    >(CertificationListViewModel.new);

class CertificationListViewModel
    extends AsyncNotifier<List<CertificationListItem>> {
  String _statusFilter = 'pending'; // 'pending', 'accepted', 'rejected'
  int? _monthFilter; // 1-12

  String get statusFilter => _statusFilter;
  int? get monthFilter => _monthFilter;

  @override
  Future<List<CertificationListItem>> build() async {
    return fetchCertifications();
  }

  Future<List<CertificationListItem>> fetchCertifications() async {
    final api = ref.read(verifyApiServiceProvider);
    return await api.getCertifications(
      status: _statusFilter,
      month: _monthFilter,
    );
  }

  Future<void> updateFilter({String? status, int? month}) async {
    if (status != null) _statusFilter = status;
    if (month != null) _monthFilter = month;
    if (month == -1) _monthFilter = null; // Use -1 to clear the month filter

    state = const AsyncLoading();
    state = await AsyncValue.guard(() => fetchCertifications());
  }
}

final certificationDetailsProvider =
    FutureProvider.family<CertificationDetails, String>((ref, id) async {
      final api = ref.read(verifyApiServiceProvider);
      return api.getCertificationDetails(id);
    });

final providerCertificationsProvider =
    FutureProvider.family<List<CertificationListItem>, String>((
      ref,
      providerId,
    ) async {
      final api = ref.read(verifyApiServiceProvider);
      return api.getProviderCertifications(providerId);
    });
