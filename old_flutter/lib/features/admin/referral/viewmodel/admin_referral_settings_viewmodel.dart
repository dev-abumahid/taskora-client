import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/data/admin_referral_api_service.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/referral_program_settings_model.dart';

// =========================================================================
// RIVERPOD 3.x PROVIDERS DEFINITIONS (SEEKER & PROVIDER)
// =========================================================================

final adminSeekerSettingsProvider = AsyncNotifierProvider<
    _BaseAdminProgramSettingsNotifier,
    ReferralProgramSettingsModel>(AdminSeekerSettingsNotifier.new);

final adminProviderSettingsProvider = AsyncNotifierProvider<
    _BaseAdminProgramSettingsNotifier,
    ReferralProgramSettingsModel>(AdminProviderSettingsNotifier.new);

/// Helper function to access the appropriate program provider dynamically
AsyncNotifierProvider<_BaseAdminProgramSettingsNotifier,
        ReferralProgramSettingsModel>
    adminProgramSettingsProvider(String program) {
  return program.toLowerCase() == 'seeker'
      ? adminSeekerSettingsProvider
      : adminProviderSettingsProvider;
}

// =========================================================================
// VIEWMODELS / NOTIFIERS
// =========================================================================

abstract class _BaseAdminProgramSettingsNotifier
    extends AsyncNotifier<ReferralProgramSettingsModel> {
  String get program;

  @override
  Future<ReferralProgramSettingsModel> build() async {
    final api = ref.read(adminReferralApiServiceProvider);
    return await api.getProgramSettings(program);
  }

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final api = ref.read(adminReferralApiServiceProvider);
      return await api.getProgramSettings(program);
    });
  }

  Future<bool> updateSettings(Map<String, dynamic> payload) async {
    try {
      final api = ref.read(adminReferralApiServiceProvider);
      final updated = await api.updateProgramSettings(
        program: program,
        payload: payload,
      );
      state = AsyncValue.data(updated);
      return true;
    } catch (e) {
      debugPrint('Error updating settings for $program: $e');
      rethrow;
    }
  }
}

class AdminSeekerSettingsNotifier
    extends _BaseAdminProgramSettingsNotifier {
  @override
  String get program => 'seeker';
}

class AdminProviderSettingsNotifier
    extends _BaseAdminProgramSettingsNotifier {
  @override
  String get program => 'provider';
}
