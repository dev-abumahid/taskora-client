import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// Persists unauthenticated Post-Task drafts locally ([SharedPreferences]) and
/// optionally mirrors them to Supabase (`pending_task_drafts` RPC) at signup
/// so cross-device sign-up -> confirmation -> login restores the full draft.
class TaskDraftService {
  TaskDraftService._();

  static const String draftKey = 'pending_post_task_draft';

  static Future<void> saveLocalDraft(Map<String, dynamic> draft) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(draftKey, jsonEncode(draft));
  }

  static Future<Map<String, dynamic>?> getLocalDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(draftKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      await prefs.remove(draftKey);
    }
    return null;
  }

  static Future<void> clearLocalDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(draftKey);
  }

  /// Generates a secure random token, uploads the current local draft to
  /// Supabase (`save_pending_task_draft` RPC), and returns the token to store
  /// in `user_metadata['pending_draft_token']`.
  ///
  /// Returns `null` if there is no local draft or if the remote RPC is
  /// unavailable (never blocks sign-up).
  static Future<String?> prepareRemoteDraftForSignup() async {
    final draft = await getLocalDraft();
    if (draft == null) return null;

    final token = _generateToken();
    try {
      await sb.Supabase.instance.client.rpc(
        'save_pending_task_draft',
        params: {'p_draft_token': token, 'p_payload': draft},
      );
      return token;
    } catch (e) {
      debugPrint('[TaskDraft] remote save skipped (non-blocking): $e');
      return null;
    }
  }

  /// Claims any cross-device draft / redirect metadata stored on [user] after
  /// login.
  ///
  /// Only Seekers may resume `/seeker/post-task`; if [isSeeker] is false
  /// (e.g. Provider), pending post-task redirect metadata is cleared and `null`
  /// is returned.
  static Future<String?> syncAfterLogin(
    sb.User user, {
    required bool isSeeker,
  }) async {
    final meta = user.userMetadata ?? const <String, dynamic>{};
    final rawToken = meta['pending_draft_token'] as String?;
    final rawRedirect = meta['pending_redirect_to'] as String?;

    if ((rawToken == null || rawToken.isEmpty) &&
        (rawRedirect == null || rawRedirect.isEmpty)) {
      return null;
    }

    if (isSeeker && rawToken != null && rawToken.isNotEmpty) {
      try {
        final existingLocal = await getLocalDraft();
        if (existingLocal == null) {
          final remote = await sb.Supabase.instance.client.rpc(
            'claim_pending_task_draft',
            params: {'p_draft_token': rawToken},
          );
          if (remote is Map<String, dynamic>) {
            await saveLocalDraft(remote);
          } else if (remote is Map) {
            await saveLocalDraft(Map<String, dynamic>.from(remote));
          }
        }
      } catch (e) {
        debugPrint('[TaskDraft] remote claim skipped (non-blocking): $e');
      }
    }

    // Clear one-time metadata keys so future normal logins do not re-trigger.
    try {
      await sb.Supabase.instance.client.auth.updateUser(
        sb.UserAttributes(
          data: {
            if (rawToken != null) 'pending_draft_token': null,
            if (rawRedirect != null) 'pending_redirect_to': null,
          },
        ),
      );
    } catch (e) {
      debugPrint('[TaskDraft] metadata cleanup skipped (non-blocking): $e');
    }

    return isSeeker ? rawRedirect : null;
  }

  static String _generateToken() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
