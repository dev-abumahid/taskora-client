import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:service_marketplace_au_frontend/core/services/socket_bridge.dart';
import 'package:service_marketplace_au_frontend/core/services/socket_io_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/core/services/storage_service.dart';
import 'package:service_marketplace_au_frontend/features/auth/model/auth_response.dart';

/// Listens to Supabase auth state changes for the lifetime of the app.
///
/// On [SIGNED_IN] or [TOKEN_REFRESHED] — persists the session locally and
/// calls [POST /users/sync] so the backend always reflects the current user.
///
/// On [SIGNED_OUT] — clears local storage.
///
/// Call [AuthListenerService.init] once from the app root and hold the
/// returned instance to prevent garbage collection.
class AuthListenerService {
  StreamSubscription<sb.AuthState>? _sub;

  AuthListenerService._();

  static AuthListenerService? _instance;

  static AuthListenerService get instance {
    _instance ??= AuthListenerService._();
    return _instance!;
  }

  /// Attach the listener. Safe to call multiple times — re-attaches only if
  /// not already listening.
  void init() {
    if (_sub != null) return;
    _sub = sb.Supabase.instance.client.auth.onAuthStateChange.listen(
      _onAuthStateChange,
      onError: (Object err) {
        debugPrint('[AuthListener] stream error: $err');
      },
    );
    debugPrint('[AuthListener] initialised');
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }

  Future<void> _onAuthStateChange(sb.AuthState data) async {
    final event = data.event;
    final session = data.session;

    debugPrint('[AuthListener] event: $event');

    if ((event == sb.AuthChangeEvent.signedIn ||
            event == sb.AuthChangeEvent.tokenRefreshed) &&
        session != null) {
      debugPrint('');
      debugPrint('══════════════════ BEARER TOKEN ══════════════════════');
      debugPrint(session.accessToken);
      debugPrint('══════════════════════════════════════════════════════');
      debugPrint('');
      await _persistSession(session);

      // Admin accounts don't use POST /users/sync; their profile is fetched
      // via GET /users/me in AuthRepository.login instead.
      // New Google OAuth users start with an empty role until completeGoogleSession
      // assigns their selected role and runs /users/sync explicitly.
      final role = session.user.userMetadata?['role'] as String? ?? '';
      if (role.isNotEmpty && role != AppConstants.roleAdmin) {
        await _syncUser(session.accessToken);
      }

      // Extract raw role configuration string safely out of user profile metadata map

      // ⚡ Connect to socket gateway and initialize customized filters
      SocketIoService.instance.connect(session.accessToken);

      return;
    }

    if (event == sb.AuthChangeEvent.signedOut) {
      SocketBridge.dispose();
      SocketIoService.instance.disconnect();
      await StorageService.clearAll();
    }
  }

  Future<void> _syncUser(
    String accessToken, {
    String? referralCode,
    String? referralSource,
  }) async {
    try {
      final user = sb.Supabase.instance.client.auth.currentUser;
      final code =
          referralCode ??
          await StorageService.getPendingReferralCode() ??
          (user?.userMetadata?['referral_code'] as String?);
      final source =
          referralSource ??
          await StorageService.getPendingReferralSource() ??
          (user?.userMetadata?['referral_source'] as String?) ??
          'link';
      final body = <String, dynamic>{};
      if (code != null && code.isNotEmpty) {
        body['referralCode'] = code;
        body['referralSource'] = source;
      }

      await ApiClient.instance.post(
        AppEndpoints.usersSync,
        data: body,
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      debugPrint('[AuthListener] /users/sync: success, body: $body');
      if (code != null) {
        await StorageService.clearPendingReferralCode();
      }
    } catch (e) {
      debugPrint('[AuthListener] /users/sync failed: $e');
    }
  }

  Future<void> _persistSession(sb.Session session) async {
    final auth = AuthResponse.fromSupabaseSession(session);
    await StorageService.saveAccessToken(auth.accessToken);
    await StorageService.saveUserRole(auth.user.role);
    await StorageService.saveUserId(auth.user.id);
  }
}
