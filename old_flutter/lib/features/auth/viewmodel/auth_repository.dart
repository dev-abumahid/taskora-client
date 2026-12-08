import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/config/app_env.dart';
import 'package:service_marketplace_au_frontend/core/config/supabase_config.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/core/services/storage_service.dart';
import 'package:service_marketplace_au_frontend/core/services/task_draft_service.dart';
import 'package:service_marketplace_au_frontend/features/auth/model/auth_request.dart';
import 'package:service_marketplace_au_frontend/features/auth/model/auth_response.dart';
import 'package:service_marketplace_au_frontend/features/auth/model/profile_completeness_response.dart';
import 'package:service_marketplace_au_frontend/features/auth/model/referral_validation_response.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

class AuthRepository {
  /// Guards router redirects while OAuth/login/draft completion
  /// (role assignment / role mismatch check / sync) is in progress.
  static final ValueNotifier<bool> isCompletingOAuth = ValueNotifier<bool>(
    false,
  );
  static bool _googleInitialized = false;

  void Function(String token)? onLogin;
  VoidCallback? onLogout;
  sb.GoTrueClient get _auth => sb.Supabase.instance.client.auth;

  static bool redirectMatchesRole(String redirectTo, String role) {
    final path = Uri.tryParse(redirectTo)?.path ?? redirectTo;
    if (role == AppConstants.roleProvider) {
      return path.startsWith('/provider');
    }
    if (role == AppConstants.roleAdmin) {
      return path.startsWith('/admin');
    }
    return path.startsWith('/seeker');
  }

  static String resolvePostAuthDestination({
    String? redirectTo,
    required String role,
  }) {
    if (redirectTo != null &&
        redirectTo.isNotEmpty &&
        redirectMatchesRole(redirectTo, role)) {
      return redirectTo;
    }
    if (role == AppConstants.roleAdmin) return RouteNames.adminDashboard;
    return role == AppConstants.roleProvider
        ? RouteNames.providerHome
        : RouteNames.seekerHome;
  }

  /// Returns true when [user] signed up via Google and has not set a password.
  static bool isGoogleOnlyUser(sb.User? user) {
    if (user == null) return false;
    if (user.userMetadata?['has_password'] == true) return false;
    final identities = user.identities ?? const [];
    if (identities.any((i) => i.provider == 'email')) return false;
    final providers = user.appMetadata['providers'];
    if (providers is List && providers.contains('email')) return false;
    final primaryProvider = user.appMetadata['provider'] as String?;
    return primaryProvider == 'google' ||
        identities.any((i) => i.provider == 'google');
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      clientId: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
          ? AppEnv.googleIosClientId
          : null,
      serverClientId: AppEnv.googleWebClientId,
    );
    _googleInitialized = true;
  }

  Future<void> _signOutGoogleSafely() async {
    if (kIsWeb) return;
    try {
      await _ensureGoogleInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      debugPrint('[GoogleAuth] signOut ignored: $e');
    }
  }

  // ── Login ──────────────────────────────────────────────────────────────────
  /// Signs the user in, then runs the post-login sync sequence:
  ///
  /// **Admin**
  ///   1. GET /users/me — fetches admin profile (non-blocking).
  ///   Skips POST /users/sync and billing steps entirely.
  ///
  /// **Provider / Seeker**
  ///   1. GET /api/users/me
  ///      • 200 → user already exists in the backend, nothing more to do.
  ///      • 404 → user is missing → POST /api/users/sync to create/sync the record.
  ///      • other error → logged and ignored (never blocks navigation).
  ///   2. (Seeker only) GET /api/billing/customer
  ///      • 200 → Stripe customer already exists, nothing to do.
  ///      • 404 or 410 → POST /api/billing/customer to create the record.
  ///      • other error → logged and ignored (never blocks navigation).
  Future<AuthResponse> login(LoginRequest request) async {
    isCompletingOAuth.value = true;
    try {
      final response = await _auth.signInWithPassword(
        email: request.email,
        password: request.password,
      );
      final session = response.session!;
      final authResponse = AuthResponse.fromSupabaseSession(session);

      // Handle role mismatch and immediately kick them out
      final tokenRole = authResponse.user.role;

      if (!request.isAdminLogin && tokenRole == AppConstants.roleAdmin) {
        await _auth.signOut();
        throw const sb.AuthException(
          'Access denied. Administrators must use the admin portal to log in.',
        );
      }

      if (request.isAdminLogin && tokenRole != AppConstants.roleAdmin) {
        await _auth.signOut();
        throw const sb.AuthException(
          'Access denied. This portal is for administrators only.',
        );
      }

      if (request.selectedRole != null &&
          tokenRole.isNotEmpty &&
          tokenRole != request.selectedRole) {
        await _auth.signOut();
        final registeredRole = tokenRole == AppConstants.roleProvider
            ? 'Provider'
            : 'Seeker';
        throw sb.AuthException(
          'Login Failed: Wrong role selected. You are registered as a $registeredRole.',
        );
      }

      await _syncAfterLogin(authResponse.accessToken);

      final effectiveRole = tokenRole.isNotEmpty
          ? tokenRole
          : (request.selectedRole ?? AppConstants.roleSeeker);
      String? pendingRedirectTo;
      if (!request.isAdminLogin) {
        pendingRedirectTo = await TaskDraftService.syncAfterLogin(
          session.user,
          isSeeker: effectiveRole == AppConstants.roleSeeker,
        );
        await StorageService.clearPendingPostAuthRedirect();
      }

      return authResponse.copyWith(pendingRedirectTo: pendingRedirectTo);
    } finally {
      isCompletingOAuth.value = false;
    }
  }

  /// Admin-only: GET /users/me to fetch admin profile (non-blocking).
  Future<void> _syncAdminMe(String accessToken) async {
    final headers = {'Authorization': 'Bearer $accessToken'};
    try {
      await ApiClient.instance.get(
        AppEndpoints.usersMe,
        options: Options(headers: headers),
      );
      debugPrint('[Login][Admin] GET /users/me: success');
    } catch (e) {
      debugPrint('[Login][Admin] GET /users/me failed (non-blocking): $e');
    }
  }

  /// GET /api/users/me → if 404, POST /api/users/sync.
  Future<void> _syncAfterLogin(String accessToken) async {
    final headers = {'Authorization': 'Bearer $accessToken'};
    try {
      await ApiClient.instance.get(
        AppEndpoints.usersMe,
        options: Options(headers: headers),
      );
      debugPrint('[Login] GET /api/users/me: 200 – user exists, skipping sync');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        debugPrint(
          '[Login] GET /api/users/me: 404 – calling POST /api/users/sync',
        );
        await _postUsersSync(headers);
      } else {
        debugPrint('[Login] GET /api/users/me failed (non-blocking): $e');
      }
    } catch (e) {
      debugPrint('[Login] GET /api/users/me failed (non-blocking): $e');
    }
  }

  /// Validates a referral code against GET /api/referrals/validate/{code}.
  Future<ReferralValidationResponse> validateReferralCode(String code) async {
    try {
      final endpoint = AppEndpoints.validateReferralCode.replaceAll(
        '{code}',
        Uri.encodeComponent(code),
      );
      final res = await ApiClient.instance.get(endpoint);
      if (res.data is Map<String, dynamic>) {
        return ReferralValidationResponse.fromJson(
          res.data as Map<String, dynamic>,
        );
      }
      return ReferralValidationResponse.invalid();
    } on DioException catch (e) {
      final msg = (e.response?.data is Map)
          ? (e.response!.data['message'] ?? e.response!.data['error'])?.toString()
          : null;
      return ReferralValidationResponse.invalid(
        message: msg ?? 'Invalid referral code',
      );
    } catch (e) {
      return ReferralValidationResponse.invalid(message: e.toString());
    }
  }

  Future<void> _postUsersSync(
    Map<String, dynamic> headers, {
    String? referralCode,
    String? referralSource,
  }) async {
    try {
      final userMeta = _auth.currentUser?.userMetadata;
      final code =
          referralCode ??
          await StorageService.getPendingReferralCode() ??
          (userMeta?['referral_code'] as String?);
      final source =
          referralSource ??
          await StorageService.getPendingReferralSource() ??
          (userMeta?['referral_source'] as String?) ??
          'link';
      final body = <String, dynamic>{};
      if (code != null && code.isNotEmpty) {
        body['referralCode'] = code;
        body['referralSource'] = source;
      }

      final res = await ApiClient.instance.post(
        AppEndpoints.usersSync,
        data: body,
        options: Options(headers: headers),
      );
      // 201 – user record created or confirmed; backend returns { "id": "..." }
      final id = (res.data as Map<String, dynamic>?)?['id'] ?? '';
      debugPrint('[Login] POST /api/users/sync: 201 – id=$id, body=$body');
      if (code != null) {
        await StorageService.clearPendingReferralCode();
      }
    } catch (e) {
      debugPrint('[Login] POST /api/users/sync failed (non-blocking): $e');
    }
  }

  /// Ensures a Stripe customer record exists for the seeker.
  ///
  /// GET /api/billing/customer
  ///   • 200 → already exists, nothing to do.
  ///   • 404 or 410 → POST /api/billing/customer to create it.
  ///   • other error → logged and ignored (never blocks navigation).
  Future<void> _syncBillingCustomer(String accessToken) async {
    final headers = {'Authorization': 'Bearer $accessToken'};
    try {
      await ApiClient.instance.get(
        AppEndpoints.billingCustomer,
        options: Options(headers: headers),
      );
      debugPrint('[Login] GET /api/billing/customer: 200 – customer exists');
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404 || status == 410) {
        debugPrint(
          '[Login] GET /api/billing/customer: $status – creating customer',
        );
        await _postBillingCustomer(headers);
      } else {
        debugPrint(
          '[Login] GET /api/billing/customer failed (non-blocking): $e',
        );
      }
    } catch (e) {
      debugPrint('[Login] GET /api/billing/customer failed (non-blocking): $e');
    }
  }

  Future<void> _postBillingCustomer(Map<String, dynamic> headers) async {
    try {
      final res = await ApiClient.instance.post(
        AppEndpoints.billingCustomer,
        options: Options(headers: headers),
      );
      // 200 → already exists (idempotent), 201 → newly created
      final customerId =
          (res.data as Map<String, dynamic>?)?['customer_id'] ?? '';
      debugPrint(
        '[Login] POST /api/billing/customer: ${res.statusCode} – customer_id=$customerId',
      );
    } catch (e) {
      debugPrint(
        '[Login] POST /api/billing/customer failed (non-blocking): $e',
      );
    }
  }

  // ── Profile Completeness ───────────────────────────────────────────────────
  // Future<ProfileCompletenessResponse?> getProfileCompleteness(String accessToken) async {
  //   try {
  //     final res = await ApiClient.instance.get(
  //       AppEndpoints.profileCompleteness,
  //       options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
  //     );
  //     final data = res.data['data'] ?? res.data;
  //     return ProfileCompletenessResponse.fromJson(data);
  //   } catch (e) {
  //     debugPrint('Profile completeness fetch failed: $e');
  //     return null;
  //   }
  // }

  // ── Register ───────────────────────────────────────────────────────────────
  /// Signs the user up. If email confirmation is required, returns an
  /// [AuthResponse] with empty tokens so the UI shows the verify-email screen.
  /// If the session is issued immediately (confirmation disabled), the
  /// [AuthListenerService] handles sync; profile update is done here.
  ///
  /// Throws an [sb.AuthException] with a user-friendly message when the email
  /// address is already registered, so the caller never proceeds with sign-up.
  Future<AuthResponse> register(
    RegisterRequest request, {
    String? referralCode,
    String? referralSource,
    String? pendingRedirectTo,
  }) async {
    if (referralCode != null && referralCode.isNotEmpty) {
      await StorageService.savePendingReferralCode(
        referralCode,
        source: referralSource ?? 'link',
      );
    }

    final shouldCarryRedirect =
        pendingRedirectTo != null &&
        pendingRedirectTo.isNotEmpty &&
        redirectMatchesRole(pendingRedirectTo, request.role);

    String? draftToken;
    if (shouldCarryRedirect) {
      await StorageService.savePendingPostAuthRedirect(
        pendingRedirectTo,
        role: request.role,
      );
      if (request.role == AppConstants.roleSeeker) {
        draftToken = await TaskDraftService.prepareRemoteDraftForSignup();
      }
    } else {
      await StorageService.clearPendingPostAuthRedirect();
    }

    final response = await _auth.signUp(
      email: request.email,
      password: request.password,
      data: {
        'first_name': request.firstName,
        'last_name': request.lastName,
        'full_name': request.fullName,
        'role': request.role,
        if (referralCode != null && referralCode.isNotEmpty) ...{
          'referral_code': referralCode,
          'referral_source': referralSource ?? 'link',
        },
        if (shouldCarryRedirect) 'pending_redirect_to': pendingRedirectTo,
        'pending_draft_token': ?draftToken,
      },
      emailRedirectTo: SupabaseConfig.emailConfirmUrl,
    );

    // ── Duplicate-email detection ─────────────────────────────────────────
    // When Supabase has email-enumeration protection enabled it returns a
    // "fake success" response for existing emails, but the `identities` list
    // will be empty. Treat this as a duplicate-email error so the UI can show
    // a clear message and stop the sign-up process immediately.
    if (response.user != null &&
        (response.user!.identities?.isEmpty ?? false)) {
      throw const sb.AuthException(
        'An account with this email address already exists. Please sign in instead.',
      );
    }

    // ── Diagnostic logging ────────────────────────────────────────────────
    debugPrint('══════════════ SUPABASE SIGN-UP RESPONSE ══════════════');
    debugPrint('User ID      : ${response.user?.id}');
    debugPrint('Email        : ${response.user?.email}');
    debugPrint(
      'Session      : ${response.session != null ? "present" : "null (email confirmation required)"}',
    );
    debugPrint(
      'Confirmed At : ${response.user?.emailConfirmedAt ?? "not confirmed yet"}',
    );
    debugPrint(
      'Confirm Sent : ${response.user?.confirmationSentAt ?? "NOT SENT — possible rate limit or SMTP issue"}',
    );
    debugPrint('Redirect URL : ${SupabaseConfig.emailConfirmUrl}');
    debugPrint('═══════════════════════════════════════════════════════');

    if (response.session != null) {
      // Email confirmation disabled — session is live immediately.
      final auth = AuthResponse.fromSupabaseSession(response.session!);
      await _updateProfile(
        request.firstName,
        request.lastName,
        auth.accessToken,
      );
      final headers = {'Authorization': 'Bearer ${auth.accessToken}'};
      await _postUsersSync(
        headers,
        referralCode: referralCode,
        referralSource: referralSource ?? 'link',
      );
      final claimedRedirect = await TaskDraftService.syncAfterLogin(
        response.session!.user,
        isSeeker: request.role == AppConstants.roleSeeker,
      );
      await StorageService.clearPendingPostAuthRedirect();
      return auth.copyWith(pendingRedirectTo: claimedRedirect);
    }

    // Email confirmation required — return a token-less response.
    return AuthResponse(
      accessToken: '',
      refreshToken: '',
      user: AuthUser.fromSupabaseUser(response.user!),
    );
  }

  // ── Resend Email Confirmation ──────────────────────────────────────────────
  Future<void> resendConfirmation(String email) async {
    await _auth.resend(
      type: sb.OtpType.signup,
      email: email,
      emailRedirectTo: SupabaseConfig.emailConfirmUrl,
    );
  }

  // ── Forgot Password ────────────────────────────────────────────────────────
  Future<MessageResponse> forgotPassword(ForgotPasswordRequest request) async {
    await _auth.resetPasswordForEmail(
      request.email,
      redirectTo: SupabaseConfig.passwordResetUrl,
    );
    return const MessageResponse(message: 'Password reset email sent.');
  }

  // ── Google Sign-In / Sign-Up ───────────────────────────────────────────────

  /// Mobile native Google Sign-In using `google_sign_in` + Supabase ID token.
  /// Returns `null` if the user cancels the native Google account picker.
  Future<AuthResponse?> signInWithGoogleMobile({
    String? selectedRole,
    String? referralCode,
    String? referralSource,
  }) async {
    isCompletingOAuth.value = true;
    try {
      if (referralCode != null && referralCode.isNotEmpty) {
        await StorageService.savePendingReferralCode(
          referralCode,
          source: referralSource ?? 'link',
        );
      }

      await _ensureGoogleInitialized();
      final googleUser = await GoogleSignIn.instance.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const sb.AuthException(
          'Unable to verify Google credentials. Please try again.',
        );
      }

      final response = await _auth.signInWithIdToken(
        provider: sb.OAuthProvider.google,
        idToken: idToken,
      );
      final session = response.session ?? _auth.currentSession;
      if (session == null) {
        throw const sb.AuthException(
          'Google sign-in did not return an active session.',
        );
      }

      return await _finalizeGoogleSession(
        session: session,
        selectedRole: selectedRole,
        referralCode: referralCode,
        referralSource: referralSource,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      throw sb.AuthException(
        e.description ?? 'Google sign-in failed. Please try again.',
      );
    } finally {
      isCompletingOAuth.value = false;
    }
  }

  /// Web OAuth start — persists role/redirect/referral context before browser redirect.
  Future<void> startGoogleOAuthWeb({
    required String selectedRole,
    String? redirectTo,
    String? referralCode,
    String? referralSource,
  }) async {
    await StorageService.savePendingOAuthContext(
      role: selectedRole,
      redirectTo: redirectTo,
    );
    if (referralCode != null && referralCode.isNotEmpty) {
      await StorageService.savePendingReferralCode(
        referralCode,
        source: referralSource ?? 'link',
      );
    }

    await _auth.signInWithOAuth(
      sb.OAuthProvider.google,
      redirectTo: SupabaseConfig.callbackUrl,
      queryParams: const {'prompt': 'select_account'},
    );
  }

  /// Completes a Google OAuth session (called from Web `AuthCallbackPage`).
  Future<AuthResponse> completeGoogleSession({
    required sb.Session session,
    String? selectedRole,
    String? referralCode,
    String? referralSource,
  }) async {
    isCompletingOAuth.value = true;
    try {
      return await _finalizeGoogleSession(
        session: session,
        selectedRole: selectedRole,
        referralCode: referralCode,
        referralSource: referralSource,
      );
    } finally {
      isCompletingOAuth.value = false;
    }
  }

  Future<AuthResponse> _finalizeGoogleSession({
    required sb.Session session,
    String? selectedRole,
    String? referralCode,
    String? referralSource,
  }) async {
    final user = session.user;
    final existingRole = (user.userMetadata?['role'] as String? ?? '').trim();

    if (existingRole == AppConstants.roleAdmin) {
      await StorageService.clearPendingOAuthContext();
      await StorageService.clearPendingReferralCode();
      await _auth.signOut();
      await _signOutGoogleSafely();
      throw const sb.AuthException(
        'Access denied. Administrators must use the admin portal to log in.',
      );
    }

    if (existingRole.isNotEmpty &&
        selectedRole != null &&
        selectedRole.isNotEmpty &&
        existingRole != selectedRole) {
      await StorageService.clearPendingOAuthContext();
      await StorageService.clearPendingReferralCode();
      await _auth.signOut();
      await _signOutGoogleSafely();
      final registeredRole = existingRole == AppConstants.roleProvider
          ? 'Provider'
          : 'Seeker';
      throw sb.AuthException(
        'Login Failed: Wrong role selected. You are registered as a $registeredRole.',
      );
    }

    if (existingRole.isEmpty) {
      final effectiveRole = (selectedRole != null && selectedRole.isNotEmpty)
          ? selectedRole
          : AppConstants.roleSeeker;
      final nameParts = _extractGoogleNameParts(user);
      final avatarUrl =
          (user.userMetadata?['avatar_url'] ?? user.userMetadata?['picture'])
              ?.toString();

      final pendingRefCode =
          referralCode ?? await StorageService.getPendingReferralCode();
      final pendingRefSource =
          referralSource ?? await StorageService.getPendingReferralSource();

      final metadata = <String, dynamic>{
        'role': effectiveRole,
        if (nameParts.$1.isNotEmpty) 'first_name': nameParts.$1,
        if (nameParts.$2.isNotEmpty) 'last_name': nameParts.$2,
        if (pendingRefCode != null && pendingRefCode.isNotEmpty) ...{
          'referral_code': pendingRefCode,
          'referral_source': pendingRefSource,
        },
      };

      await _auth.updateUser(sb.UserAttributes(data: metadata));
      final refreshed = await _auth.refreshSession();
      final activeSession = refreshed.session ?? _auth.currentSession ?? session;

      final auth = AuthResponse.fromSupabaseSession(activeSession);
      await StorageService.saveAccessToken(auth.accessToken);
      await StorageService.saveUserRole(auth.user.role);
      await StorageService.saveUserId(auth.user.id);

      await _postUsersSync(
        {'Authorization': 'Bearer ${auth.accessToken}'},
        referralCode: pendingRefCode,
        referralSource: pendingRefSource,
      );

      if (nameParts.$1.isNotEmpty) {
        await _updateProfile(
          nameParts.$1,
          nameParts.$2,
          auth.accessToken,
          avatarUrl: avatarUrl,
        );
      }

      await StorageService.clearPendingOAuthContext();
      await StorageService.clearPendingPostAuthRedirect();
      return auth;
    }

    // Existing non-admin Google/merged user with matching role.
    final auth = AuthResponse.fromSupabaseSession(session);
    await StorageService.saveAccessToken(auth.accessToken);
    await StorageService.saveUserRole(auth.user.role);
    await StorageService.saveUserId(auth.user.id);
    await StorageService.clearPendingOAuthContext();
    await _syncAfterLogin(auth.accessToken);
    await StorageService.clearPendingReferralCode();
    final claimedRedirect = await TaskDraftService.syncAfterLogin(
      session.user,
      isSeeker: existingRole == AppConstants.roleSeeker,
    );
    await StorageService.clearPendingPostAuthRedirect();
    return auth.copyWith(pendingRedirectTo: claimedRedirect);
  }

  (String, String) _extractGoogleNameParts(sb.User user) {
    final meta = user.userMetadata ?? const <String, dynamic>{};
    final explicitFirst = (meta['first_name'] as String? ?? '').trim();
    final explicitLast = (meta['last_name'] as String? ?? '').trim();
    if (explicitFirst.isNotEmpty) {
      return (explicitFirst, explicitLast);
    }

    final given = (meta['given_name'] as String? ?? '').trim();
    final family = (meta['family_name'] as String? ?? '').trim();
    if (given.isNotEmpty) {
      return (given, family);
    }

    final fullName = ((meta['full_name'] ?? meta['name']) as String? ?? '')
        .trim();
    if (fullName.isNotEmpty) {
      final parts = fullName.split(RegExp(r'\s+'));
      final first = parts.first;
      final last = parts.length > 1 ? parts.sublist(1).join(' ') : '';
      return (first, last);
    }

    final emailPrefix = (user.email ?? '').split('@').first.trim();
    return (emailPrefix, '');
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  /// Signs out. [AuthListenerService] clears local storage on SIGNED_OUT.
  Future<void> logout() async {
    await _signOutGoogleSafely();
    await _auth.signOut();
    onLogout?.call();
  }

  // ── Handle confirmed session (email link clicked) ──────────────────────────
  /// Called from [AuthConfirmPage] after the SIGNED_IN event fires.
  /// Updates the user profile with first/last name from Supabase metadata.
  /// Sync and session persistence are handled by [AuthListenerService].
  Future<void> handleConfirmedSession(sb.Session session) async {
    final firstName = session.user.userMetadata?['first_name'] as String? ?? '';
    final lastName = session.user.userMetadata?['last_name'] as String? ?? '';
    if (firstName.isNotEmpty) {
      await _updateProfile(firstName, lastName, session.accessToken);
    }
    final headers = {'Authorization': 'Bearer ${session.accessToken}'};
    await _postUsersSync(headers);
  }

  // ── Restore session on app start ───────────────────────────────────────────
  /// Returns the current session if one exists in Supabase's local storage.
  Future<AuthResponse?> restoreSession() async {
    final session = _auth.currentSession;
    if (session == null) return null;
    return AuthResponse.fromSupabaseSession(session);
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Posts the user's basic profile to [AppEndpoints.meProfile].
  Future<void> _updateProfile(
    String firstName,
    String lastName,
    String accessToken, {
    String? avatarUrl,
  }) async {
    try {
      final request = ProfileUpdateRequest(
        firstName: firstName,
        lastName: lastName,
        avatarUrl: (avatarUrl != null && avatarUrl.isNotEmpty)
            ? avatarUrl
            : null,
      );
      await ApiClient.instance.post(
        AppEndpoints.meProfile,
        data: request.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      debugPrint('Profile update: success');
    } catch (e) {
      debugPrint('Profile update failed: $e');
    }
  }
}
