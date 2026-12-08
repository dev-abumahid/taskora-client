import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';

void invalidateEverything(WidgetRef ref) {
  ref.invalidate(providerCompletenessViewModelProvider);
}
