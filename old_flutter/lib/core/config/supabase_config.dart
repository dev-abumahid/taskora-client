import 'package:flutter/foundation.dart';
import 'package:service_marketplace_au_frontend/core/config/app_env.dart';

/// Supabase project credentials.
///
/// SECURITY: Only the [anonKey] is safe to ship in the client.
/// The service-role key must NEVER be included here — use it
/// exclusively in server-side / edge functions.
class SupabaseConfig {
  SupabaseConfig._();

  static String get url => AppEnv.supabaseUrl;

  static String get anonKey => AppEnv.supabaseAnonKey;

  // ── Redirect URLs (used for web deep-linking) ─────────────────────────────

  /// Dynamically obtains current browser origin on Web (e.g. 'http://localhost:5172' or 'https://taskoraservices.com.au')
  static String get _webOrigin {
    if (kIsWeb) {
      final origin = Uri.base.origin;
      if (origin.isNotEmpty && origin != 'null') {
        return origin;
      }
    }
    return '';
  }

  /// OAuth / magic-link callback after sign-in.
  static String get callbackUrl {
    final origin = _webOrigin;
    if (origin.isNotEmpty) {
      return '$origin/#/auth/callback';
    }
    return AppEnv.supabaseCallbackUrl ??
        'https://taskoraservices.com.au/#/auth/callback';
  }

  /// Redirect target for password-reset emails.
  static String get passwordResetUrl {
    final origin = _webOrigin;
    if (origin.isNotEmpty) {
      return '$origin/#/auth/reset';
    }
    return AppEnv.supabasePasswordResetUrl ??
        'https://taskoraservices.com.au/#/auth/reset';
  }

  /// Redirect target for email-confirmation links.
  static String get emailConfirmUrl {
    final origin = _webOrigin;
    if (origin.isNotEmpty) {
      return '$origin/#/auth/confirm';
    }
    return AppEnv.supabaseEmailConfirmUrl ??
        'https://taskoraservices.com.au/#/auth/confirm';
  }
}
