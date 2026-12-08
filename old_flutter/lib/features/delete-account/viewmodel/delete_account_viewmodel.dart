import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/delete-account/model/delete_account/delete_account_request.dart';
import 'package:service_marketplace_au_frontend/features/delete-account/model/delete_account/delete_account_response.dart';
import 'package:service_marketplace_au_frontend/features/delete-account/viewmodel/delete_account_repository.dart';

final deleteAccountViewModelProvider =
    AsyncNotifierProvider.autoDispose<DeleteAccountViewModel, void>(
      DeleteAccountViewModel.new,
    );

class DeleteAccountViewModel extends AsyncNotifier<void> {
  @override
  void build() {
    return;
  }

  /// Handles both identity verification via Supabase and backend database cleanup.
  /// [email] can be null if you are running it from an authenticated dialog session.
  Future<DeleteAccountResponse?> verifyAndDeleteAccount({
    String? email,
    String? password,
    bool skipPasswordVerification = false,
  }) async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard<DeleteAccountResponse>(() async {
      final supabase = Supabase.instance.client;

      // Determine target email
      final operationalEmail =
          email?.trim() ?? supabase.auth.currentUser?.email;
      if (operationalEmail == null) {
        throw Exception("Authentication session data not found.");
      }

      if (skipPasswordVerification) {
        final user = supabase.auth.currentUser;
        if (user == null || !AuthRepository.isGoogleOnlyUser(user)) {
          throw Exception("Password verification is required.");
        }
      } else {
        // 1. Re-authenticate user via Supabase first to verify the password.
        // We do NOT sign out beforehand. Attempting to sign in with active session
        // will either refresh the token or fail safely if the password is wrong.
        await supabase.auth.signInWithPassword(
          email: operationalEmail,
          password: password ?? '',
        );

        // Verify the user profile is active and valid after re-auth
        final user = supabase.auth.currentUser;
        if (user == null) {
          throw Exception("Password does not match.");
        }
      }

      // 2. Execute the actual backend API request profile erasure
      final repoResponse = await ref
          .read(deleteAccountRepositoryProvider)
          .deleteAccount(request: DeleteAccountRequest());

      await ref.read(authViewmodelProvider.notifier).logout();

      return repoResponse;
    });

    if (result.hasError) {
      state = AsyncError(result.error!, result.stackTrace!);
      throw result.error!;
    }

    state = const AsyncData(null);
    return result.value;
  }
}
