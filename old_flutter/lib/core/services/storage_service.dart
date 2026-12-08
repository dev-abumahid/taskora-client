import 'package:shared_preferences/shared_preferences.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class StorageService {
  StorageService._();

  static Future<SharedPreferences> get _prefs =>
      SharedPreferences.getInstance();

  // Access Token
  static Future<void> saveAccessToken(String token) async {
    final prefs = await _prefs;
    await prefs.setString(AppConstants.kAccessToken, token);
  }

  static Future<String?> getAccessToken() async {
    final prefs = await _prefs;
    return prefs.getString(AppConstants.kAccessToken);
  }

  // User Role
  static Future<void> saveUserRole(String role) async {
    final prefs = await _prefs;
    await prefs.setString(AppConstants.kUserRole, role);
  }

  static Future<String?> getUserRole() async {
    final prefs = await _prefs;
    return prefs.getString(AppConstants.kUserRole);
  }

  // User Id
  static Future<void> saveUserId(String id) async {
    final prefs = await _prefs;
    await prefs.setString(AppConstants.kUserId, id);
  }

  static Future<String?> getUserId() async {
    final prefs = await _prefs;
    return prefs.getString(AppConstants.kUserId);
  }

  // Pending Referral Attribution
  static const String _kPendingReferralCode = 'pending_referral_code';
  static const String _kPendingReferralSource = 'pending_referral_source';

  static Future<void> savePendingReferralCode(
    String code, {
    String source = 'link',
  }) async {
    final prefs = await _prefs;
    await prefs.setString(_kPendingReferralCode, code);
    await prefs.setString(_kPendingReferralSource, source);
  }

  static Future<String?> getPendingReferralCode() async {
    final prefs = await _prefs;
    return prefs.getString(_kPendingReferralCode);
  }

  static Future<String?> getPendingReferralSource() async {
    final prefs = await _prefs;
    return prefs.getString(_kPendingReferralSource) ?? 'link';
  }

  static Future<void> clearPendingReferralCode() async {
    final prefs = await _prefs;
    await prefs.remove(_kPendingReferralCode);
    await prefs.remove(_kPendingReferralSource);
  }

  // Pending OAuth Context (preserved across Web OAuth redirects)
  static const String _kPendingOAuthRole = 'pending_oauth_role';
  static const String _kPendingOAuthRedirectTo = 'pending_oauth_redirect_to';

  static Future<void> savePendingOAuthContext({
    required String role,
    String? redirectTo,
  }) async {
    final prefs = await _prefs;
    await prefs.setString(_kPendingOAuthRole, role);
    if (redirectTo != null && redirectTo.isNotEmpty) {
      await prefs.setString(_kPendingOAuthRedirectTo, redirectTo);
    } else {
      await prefs.remove(_kPendingOAuthRedirectTo);
    }
  }

  static Future<String?> getPendingOAuthRole() async {
    final prefs = await _prefs;
    return prefs.getString(_kPendingOAuthRole);
  }

  static Future<String?> getPendingOAuthRedirectTo() async {
    final prefs = await _prefs;
    return prefs.getString(_kPendingOAuthRedirectTo);
  }

  static Future<void> clearPendingOAuthContext() async {
    final prefs = await _prefs;
    await prefs.remove(_kPendingOAuthRole);
    await prefs.remove(_kPendingOAuthRedirectTo);
  }

  // Pending Post-Auth Redirect (survives Email Sign-Up -> Verify Email -> Login)
  static const String _kPendingPostAuthRedirectTo =
      'pending_post_auth_redirect_to';
  static const String _kPendingPostAuthRole = 'pending_post_auth_role';
  static const String _kPendingPostAuthTimestamp =
      'pending_post_auth_timestamp';
  static const Duration _pendingRedirectTtl = Duration(minutes: 30);

  static Future<void> savePendingPostAuthRedirect(
    String? redirectTo, {
    String? role,
  }) async {
    if (redirectTo == null || redirectTo.isEmpty) return;
    final prefs = await _prefs;
    await prefs.setString(_kPendingPostAuthRedirectTo, redirectTo);
    if (role != null && role.isNotEmpty) {
      await prefs.setString(_kPendingPostAuthRole, role);
    } else {
      await prefs.remove(_kPendingPostAuthRole);
    }
    await prefs.setInt(
      _kPendingPostAuthTimestamp,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Returns `(redirectTo, role)` if a non-expired pending redirect is stored.
  static Future<(String?, String?)> getPendingPostAuthRedirect() async {
    final prefs = await _prefs;
    final redirectTo = prefs.getString(_kPendingPostAuthRedirectTo);
    if (redirectTo == null || redirectTo.isEmpty) {
      return (null, null);
    }
    final savedAtMs = prefs.getInt(_kPendingPostAuthTimestamp);
    if (savedAtMs != null) {
      final age = DateTime.now().millisecondsSinceEpoch - savedAtMs;
      if (age > _pendingRedirectTtl.inMilliseconds) {
        await clearPendingPostAuthRedirect();
        return (null, null);
      }
    }
    return (redirectTo, prefs.getString(_kPendingPostAuthRole));
  }

  static Future<void> clearPendingPostAuthRedirect() async {
    final prefs = await _prefs;
    await prefs.remove(_kPendingPostAuthRedirectTo);
    await prefs.remove(_kPendingPostAuthRole);
    await prefs.remove(_kPendingPostAuthTimestamp);
  }

  // Clear auth keys on logout / sign-out without wiping unauthenticated task drafts.
  static Future<void> clearAll() async {
    final prefs = await _prefs;
    await prefs.remove(AppConstants.kAccessToken);
    await prefs.remove(AppConstants.kUserRole);
    await prefs.remove(AppConstants.kUserId);
    await prefs.remove(AppConstants.kFcmToken);
    await prefs.remove(_kPendingReferralCode);
    await prefs.remove(_kPendingReferralSource);
    await prefs.remove(_kPendingOAuthRole);
    await prefs.remove(_kPendingOAuthRedirectTo);
    await prefs.remove('${_kProfileIncompleteDismissedPrefix}default');
    await prefs.remove(
      '${_kProfileIncompleteDismissedPrefix}provider_default',
    );
  }

  // Profile Incomplete Card Snooze (per-user, per-role 24-hour cooldown)
  static const String _kProfileIncompleteDismissedPrefix =
      'profile_incomplete_dismissed_at_';
  static const Duration profileIncompleteSnoozeDuration = Duration(hours: 24);

  static String _profileIncompleteDismissedKey(
    String? userId, {
    String cardType = 'seeker',
  }) {
    final scope = (userId != null && userId.isNotEmpty) ? userId : 'default';
    final prefix = cardType == 'seeker'
        ? _kProfileIncompleteDismissedPrefix
        : '$_kProfileIncompleteDismissedPrefix${cardType}_';
    return '$prefix$scope';
  }

  static Future<void> dismissProfileIncompleteCard({
    String? userId,
    DateTime? now,
    String cardType = 'seeker',
  }) async {
    final prefs = await _prefs;
    final resolvedUserId = userId ?? prefs.getString(AppConstants.kUserId);
    final key = _profileIncompleteDismissedKey(
      resolvedUserId,
      cardType: cardType,
    );
    final timestamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
    await prefs.setInt(key, timestamp);
  }

  static Future<bool> isProfileIncompleteCardSnoozed({
    String? userId,
    Duration snoozeDuration = profileIncompleteSnoozeDuration,
    DateTime? now,
    String cardType = 'seeker',
  }) async {
    final prefs = await _prefs;
    final resolvedUserId = userId ?? prefs.getString(AppConstants.kUserId);
    final key = _profileIncompleteDismissedKey(
      resolvedUserId,
      cardType: cardType,
    );
    final dismissedAtMs = prefs.getInt(key);
    if (dismissedAtMs == null) return false;

    final elapsedMs =
        (now ?? DateTime.now()).millisecondsSinceEpoch - dismissedAtMs;
    if (elapsedMs < 0 || elapsedMs >= snoozeDuration.inMilliseconds) {
      await prefs.remove(key);
      return false;
    }
    return true;
  }

  static Future<void> clearProfileIncompleteDismissal({
    String? userId,
    String cardType = 'seeker',
  }) async {
    final prefs = await _prefs;
    final resolvedUserId = userId ?? prefs.getString(AppConstants.kUserId);
    await prefs.remove(
      _profileIncompleteDismissedKey(resolvedUserId, cardType: cardType),
    );
  }

  // Is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // FCM Token
  static Future<bool> saveFcmToken(String token) async {
    final prefs = await _prefs;
    return await prefs.setString(AppConstants.kFcmToken, token);
  }

  static Future<String?> getFcmToken() async {
    final prefs = await _prefs;
    return prefs.getString(AppConstants.kFcmToken);
  }
}
