import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/model/get_provider_profile_completeness_response_data.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final providerCompletenessViewModelProvider =
    AsyncNotifierProvider<
      ProviderCompletenessViewModel,
      GetProviderProfileCompletenessResponseData?
    >(ProviderCompletenessViewModel.new);

class ProviderCompletenessViewModel
    extends AsyncNotifier<GetProviderProfileCompletenessResponseData?> {
  @override
  Future<GetProviderProfileCompletenessResponseData?> build() async {
    return _fetchProfileCompleteness();
  }

  Future<GetProviderProfileCompletenessResponseData?>
  _fetchProfileCompleteness() async {
    try {
      final user = await Supabase.instance.client.auth.getUser();
      if (user.user?.userMetadata?['role'] == 'admin') return null;
      return await ref
          .read(providerCompletenessRepositoryProvider)
          .getProfileCompleteness();
    } catch (_) {
      return null;
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchProfileCompleteness());
  }
}
