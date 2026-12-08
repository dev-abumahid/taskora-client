import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/storage_service.dart';
import '../../../../shared/constants/profile_status.dart';
import '../../account_setting/viewmodel/profile_repo.dart';
import 'profile_completeness_state.dart';

final profileCompletenessProvider =
    AsyncNotifierProvider.autoDispose<
      ProfileCompletenessViewModel,
      ProfileCompletenessState
    >(() => ProfileCompletenessViewModel());

class ProfileCompletenessViewModel
    extends AsyncNotifier<ProfileCompletenessState> {
  @override
  FutureOr<ProfileCompletenessState> build() {
    return const ProfileCompletenessState();
  }

  Future<void> fetchProfileCompleteness() async {
    final current = state.value ?? const ProfileCompletenessState();
    if (!current.hasChecked) {
      state = const AsyncLoading();
    }

    final result = await AsyncValue.guard(
      () => ref.read(profileRepoProvider).fetchCompleteness(),
    );

    if (result.hasError || !result.hasValue) {
      state = AsyncData(
        current.copyWith(errorMessage: 'Failed to fetch profile completeness'),
      );
      return;
    }

    await result.requireValue.fold(
      (failure) async {
        state = AsyncData(current.copyWith(errorMessage: failure.message));
      },
      (response) async {
        final data = response.data;
        if (data == null) {
          state = AsyncData(current.copyWith(hasChecked: false));
          return;
        }

        final profileStepDone = data.profile == ProfileStatus.completed;
        final phoneVerified = data.phoneVerified ?? true;
        final isComplete =
            data.completed ?? (profileStepDone && phoneVerified);

        if (isComplete) {
          await StorageService.clearProfileIncompleteDismissal();
          state = AsyncData(
            current.copyWith(
              hasChecked: true,
              isProfileComplete: true,
              isProfileStepDone: true,
              isPhoneVerified: true,
              isDismissed: false,
              errorMessage: null,
            ),
          );
          return;
        }

        final isSnoozed =
            await StorageService.isProfileIncompleteCardSnoozed();
        state = AsyncData(
          current.copyWith(
            hasChecked: true,
            isProfileComplete: false,
            isProfileStepDone: profileStepDone,
            isPhoneVerified: phoneVerified,
            isDismissed: isSnoozed,
            errorMessage: null,
          ),
        );
      },
    );
  }

  Future<void> dismissCard() async {
    final current = state.value ?? const ProfileCompletenessState();
    state = AsyncData(current.copyWith(isDismissed: true));
    await StorageService.dismissProfileIncompleteCard();
  }
}
