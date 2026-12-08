import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/services/socket_bridge.dart';
import 'package:service_marketplace_au_frontend/core/services/socket_io_service.dart';
import 'package:service_marketplace_au_frontend/core/services/storage_service.dart';
import 'package:service_marketplace_au_frontend/core/services/task_draft_service.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/chat_socket_provider.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/viewmodel/badge_provider.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/viewmodel/badge_viewmodel.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/auth/model/auth_request.dart';
import 'package:service_marketplace_au_frontend/features/auth/model/auth_response.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';

import '../../common/fcm/fcm_token_repo.dart';

// ── Provider ─────────────────────────────────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(),
);

final authViewmodelProvider = AsyncNotifierProvider<AuthViewmodel, AuthState>(
  AuthViewmodel.new,
);

/// One-shot snackbar queued before navigation (logout, auth-guard redirect, etc.).
class PendingSnackbarMessage {
  final String message;
  final bool isError;

  const PendingSnackbarMessage(this.message, {this.isError = false});
}

/// Holds a one-shot snackbar message that the next page should display.
/// Set it before triggering a navigation (e.g. logout), then clear it after
/// showing so it never shows twice.
final pendingSnackbarProvider =
    NotifierProvider<PendingSnackbarNotifier, PendingSnackbarMessage?>(
      PendingSnackbarNotifier.new,
    );

class PendingSnackbarNotifier extends Notifier<PendingSnackbarMessage?> {
  @override
  PendingSnackbarMessage? build() => null;

  void set(String message, {bool isError = false}) =>
      state = PendingSnackbarMessage(message, isError: isError);

  void clear() => state = null;
}

// ── State ─────────────────────────────────────────────────────────────────────

class AuthState {
  final AuthResponse? authResponse;
  final String? errorMessage;

  const AuthState({this.authResponse, this.errorMessage});

  /// User has a live session (email confirmed or confirmation not required).
  bool get isAuthenticated =>
      authResponse != null && authResponse!.accessToken.isNotEmpty;

  /// User signed up but must click the confirmation link before accessing the app.
  bool get awaitingEmailConfirmation =>
      authResponse != null && authResponse!.accessToken.isEmpty;

  AuthState copyWith({AuthResponse? authResponse, String? errorMessage}) =>
      AuthState(
        authResponse: authResponse ?? this.authResponse,
        errorMessage: errorMessage,
      );
}

// ── Viewmodel ─────────────────────────────────────────────────────────────────

class AuthViewmodel extends AsyncNotifier<AuthState> {
  late AuthRepository _repository;

  @override
  Future<AuthState> build() async {
    _repository = ref.read(authRepositoryProvider);
    // Try to restore an existing Supabase session (survives hot-restart and
    // browser page-refresh). The Supabase SDK auto-refreshes expired JWTs, so
    // if a valid session is stored locally we can use it immediately.
    final restored = await _repository.restoreSession();
    if (restored != null) {
      final token = restored.accessToken;

      if (!SocketIoService.instance.isConnected) {
        SocketIoService.instance.connect(token);
        ref.read(socketBridgeProvider);
      }

      // Load initial badge counts for notifications and messages
      ref.read(badgeViewModelProvider).loadBadges();

      return AuthState(authResponse: restored);
    }
    return const AuthState();
  }

  // ── Login ──────────────────────────────────────────────────────────────────
  Future<void> login({
    required String email,
    required String password,
    String? selectedRole,
    bool isAdminLogin = false,
  }) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final response = await _repository.login(
        LoginRequest(
          email: email,
          password: password,
          selectedRole: selectedRole,
          isAdminLogin: isAdminLogin,
        ),
      );

      final authState = AuthState(authResponse: response);

      _connectSocketAndBadges(response.accessToken);

      return authState;
    });

    _mapAuthError();
  }

  // ── Google Sign-In / Sign-Up ───────────────────────────────────────────────
  Future<void> signInWithGoogle({
    required String selectedRole,
    String? redirectTo,
    String? referralCode,
    String? referralSource,
  }) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      if (kIsWeb) {
        await _repository.startGoogleOAuthWeb(
          selectedRole: selectedRole,
          redirectTo: redirectTo,
          referralCode: referralCode,
          referralSource: referralSource,
        );
        return const AuthState();
      }

      final response = await _repository.signInWithGoogleMobile(
        selectedRole: selectedRole,
        referralCode: referralCode,
        referralSource: referralSource,
      );
      if (response == null) {
        return const AuthState();
      }

      _connectSocketAndBadges(response.accessToken);
      return AuthState(authResponse: response);
    });

    _mapAuthError();
  }

  /// Completes a Google OAuth callback session on Web and updates auth state.
  Future<void> completeGoogleCallbackSession({
    required sb.Session session,
    String? selectedRole,
    String? referralCode,
    String? referralSource,
  }) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final response = await _repository.completeGoogleSession(
        session: session,
        selectedRole: selectedRole,
        referralCode: referralCode,
        referralSource: referralSource,
      );
      _connectSocketAndBadges(response.accessToken);
      return AuthState(authResponse: response);
    });

    _mapAuthError();
  }

  void _connectSocketAndBadges(String token) {
    SocketIoService.instance.connect(token);
    ref.read(socketBridgeProvider);
    ref.read(badgeViewModelProvider).loadBadges();
  }

  // ── Register ───────────────────────────────────────────────────────────────
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String role = AppConstants.roleSeeker,
    String? referralCode,
    String? referralSource,
    String? pendingRedirectTo,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final response = await _repository.register(
        RegisterRequest(
          firstName: firstName,
          lastName: lastName,
          email: email,
          password: password,
          role: role,
        ),
        referralCode: referralCode,
        referralSource: referralSource,
        pendingRedirectTo: pendingRedirectTo,
      );
      return AuthState(authResponse: response);
    });
    _mapAuthError();
  }

  // ── Forgot Password ────────────────────────────────────────────────────────
  Future<void> forgotPassword({required String email}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.forgotPassword(ForgotPasswordRequest(email: email));
      return const AuthState();
    });
    _mapAuthError();
  }

  // ── Resend Confirmation Email ────────────────────────────────────────────
  Future<void> resendConfirmation({required String email}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.resendConfirmation(email);
      return const AuthState();
    });
    _mapAuthError();
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await sb.Supabase.instance.client.auth.signOut();
      final fcm = await StorageService.getFcmToken();

      if (fcm != null && fcm != '') {
        final fcmRepo = ref.read(fcmRepoProvider);
        await fcmRepo.deleteFcm(fcm);
      }

      await _repository.logout();
      await StorageService.clearPendingPostAuthRedirect();
      await TaskDraftService.clearLocalDraft();
      SocketIoService.instance.disconnect();
      SocketBridge.dispose();

      // Clear badge counts so the previous user's numbers don't linger
      // for whoever logs in next.
      ref.read(badgeProvider.notifier)
        ..setNotificationCount(0)
        ..setMessageCount(0);

      return const AuthState();
    });
  }

  // ── Error helper ───────────────────────────────────────────────────────────
  /// Maps Supabase [AuthException] (and generic errors) to a human-readable
  /// message and transitions the state to [AsyncData] so the UI can show
  /// a snackbar without crashing on [AsyncError].
  void _mapAuthError() {
    state.whenOrNull(
      error: (err, _) {
        String message = 'Something went wrong. Please try again.';

        if (err is sb.AuthRetryableFetchException) {
          message = err.message;
          state = AsyncData(AuthState(errorMessage: message));

          return;
        }

        if (err is sb.AuthException) {
          final raw = err.message.toLowerCase();
          if (raw.contains('already exists') ||
              raw.contains('already registered') ||
              raw.contains('email address already')) {
            message =
                'An account with this email address already exists. Please sign in instead.';
          } else if (raw.contains('invalid login credentials') ||
              raw.contains('invalid_credentials') ||
              raw.contains('email not found') ||
              raw.contains('user not found')) {
            message =
                'Incorrect email or password. Please check your credentials and try again.';
          } else if (raw.contains('invalid password') ||
              raw.contains('wrong password')) {
            message = 'Password is incorrect. Please try again.';
          } else if (raw.contains('email') &&
              (raw.contains('invalid') || raw.contains('format'))) {
            message =
                'The email address you entered is not valid. Please check and try again.';
          } else if (raw.contains('email not confirmed') ||
              raw.contains('email_not_confirmed')) {
            message =
                'Your email address has not been confirmed. Please check your inbox and verify your email.';
          } else if (raw.contains('too many requests') ||
              raw.contains('rate limit') ||
              raw.contains('over_email_send_rate_limit')) {
            message =
                'Too many attempts. Please wait a moment before trying again.';
          } else if (raw.contains('network') ||
              raw.contains('connection') ||
              raw.contains('socket')) {
            message =
                'Network error. Please check your internet connection and try again.';
          } else {
            message = err.message;
          }
        }
        state = AsyncData(AuthState(errorMessage: message));
      },
    );
  }
}
