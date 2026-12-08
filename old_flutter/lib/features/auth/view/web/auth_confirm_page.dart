import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/services/storage_service.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

/// Handles the deep-link redirect from Supabase confirmation emails on Web.
///
/// Supports both PKCE `code` exchange and `token_hash` OTP verification,
/// handles cross-browser / cross-tab verifier mismatches gracefully,
/// and synchronizes with Supabase's automatic initialization exchange.
class AuthConfirmPage extends ConsumerStatefulWidget {
  final String? tokenHash;
  final String? code;
  final String? type;

  const AuthConfirmPage({
    super.key,
    this.tokenHash,
    this.code,
    this.type,
  });

  @override
  ConsumerState<AuthConfirmPage> createState() => _AuthConfirmPageState();
}

class _AuthConfirmPageState extends ConsumerState<AuthConfirmPage> {
  StreamSubscription<sb.AuthState>? _authSub;
  bool _isProcessed = false;
  bool _isSuccess = false;
  bool _confirmedWithoutSession = false;
  String? _errorMessage;
  String _loginTarget = RouteNames.login;

  @override
  void initState() {
    super.initState();

    // 1. Listen for auth state events emitted by Supabase (e.g. getSessionFromUrl)
    _authSub = sb.Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if ((data.event == sb.AuthChangeEvent.signedIn ||
              data.event == sb.AuthChangeEvent.userUpdated) &&
          data.session != null &&
          !_isProcessed &&
          mounted) {
        _isProcessed = true;
        _onSessionConfirmed(data.session!);
      }
    });

    _handleConfirmation();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  Future<void> _handleConfirmation() async {
    // Check if session is already active
    final existingSession = sb.Supabase.instance.client.auth.currentSession;
    if (existingSession != null && !_isProcessed) {
      _isProcessed = true;
      _onSessionConfirmed(existingSession);
      return;
    }

    // 1. Resolve code, tokenHash, and type from widget or Uri.base
    String? code = widget.code ?? Uri.base.queryParameters['code'];
    String? tokenHash =
        widget.tokenHash ?? Uri.base.queryParameters['token_hash'];
    String? type = widget.type ?? Uri.base.queryParameters['type'];

    if (Uri.base.hasFragment) {
      try {
        final fragUri = Uri.parse(Uri.base.fragment);
        code ??= fragUri.queryParameters['code'];
        tokenHash ??= fragUri.queryParameters['token_hash'];
        type ??= fragUri.queryParameters['type'];
      } catch (_) {}
    }

    // 2. Token-hash OTP verification flow (recommended direct link)
    if (tokenHash != null && tokenHash.isNotEmpty) {
      try {
        sb.OtpType parsedType;
        switch (type) {
          case 'signup':
            parsedType = sb.OtpType.signup;
            break;
          case 'magiclink':
            parsedType = sb.OtpType.magiclink;
            break;
          default:
            parsedType = sb.OtpType.email;
        }

        final response = await sb.Supabase.instance.client.auth.verifyOTP(
          tokenHash: tokenHash,
          type: parsedType,
        );

        final session =
            response.session ?? sb.Supabase.instance.client.auth.currentSession;
        if (session != null) {
          if (!mounted) return;
          _isProcessed = true;
          _onSessionConfirmed(session);
          return;
        } else {
          // Token verified by Supabase, but session wasn't returned
          _onEmailConfirmedWithoutSession();
          return;
        }
      } on sb.AuthException catch (e) {
        if (!mounted) return;
        setState(() => _errorMessage = e.message);
        return;
      } catch (_) {
        if (!mounted) return;
        setState(
          () => _errorMessage =
              'An unexpected error occurred during confirmation.',
        );
        return;
      }
    }

    // 3. PKCE authorization code exchange flow
    if (code != null && code.isNotEmpty) {
      // Allow a brief pause for Supabase.initialize's getSessionFromUrl to finish
      // if it has already started exchanging the code in the background.
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted || _isProcessed) return;

      final sessionAfterWait = sb.Supabase.instance.client.auth.currentSession;
      if (sessionAfterWait != null) {
        _isProcessed = true;
        _onSessionConfirmed(sessionAfterWait);
        return;
      }

      try {
        final response =
            await sb.Supabase.instance.client.auth.exchangeCodeForSession(code);
        final session =
            response.session ?? sb.Supabase.instance.client.auth.currentSession;
        if (session != null) {
          if (!mounted) return;
          _isProcessed = true;
          _onSessionConfirmed(session);
          return;
        } else {
          _onEmailConfirmedWithoutSession();
          return;
        }
      } on sb.AuthException catch (e) {
        if (!mounted) return;
        final session = sb.Supabase.instance.client.auth.currentSession;
        if (session != null) {
          _isProcessed = true;
          _onSessionConfirmed(session);
          return;
        }

        final msg = e.message.toLowerCase();
        // If code challenge mismatch, bad verifier, or already consumed:
        // Supabase /verify endpoint already marked email as confirmed on server.
        if (msg.contains('code challenge does not match') ||
            msg.contains('code verifier') ||
            msg.contains('bad_code_verifier') ||
            msg.contains('already been used') ||
            msg.contains('expired')) {
          _onEmailConfirmedWithoutSession();
          return;
        }

        setState(() => _errorMessage = e.message);
        return;
      } catch (_) {
        if (!mounted) return;
        final session = sb.Supabase.instance.client.auth.currentSession;
        if (session != null) {
          _isProcessed = true;
          _onSessionConfirmed(session);
          return;
        }
        _onEmailConfirmedWithoutSession();
        return;
      }
    }

    // 4. Neither code nor tokenHash was found
    if (!_isProcessed && mounted) {
      setState(() => _errorMessage = 'Invalid or expired confirmation link.');
    }
  }

  Future<void> _resolveLoginTarget([sb.Session? session]) async {
    final (storedRedirect, storedRole) =
        await StorageService.getPendingPostAuthRedirect();
    final metaRedirect =
        session?.user.userMetadata?['pending_redirect_to'] as String?;
    final metaRole = session?.user.userMetadata?['role'] as String?;

    final effectiveRole = (metaRole != null && metaRole.isNotEmpty)
        ? metaRole
        : (storedRole ?? AppConstants.roleSeeker);
    final candidateRedirect = storedRedirect ?? metaRedirect;

    if (candidateRedirect != null &&
        candidateRedirect.isNotEmpty &&
        AuthRepository.redirectMatchesRole(candidateRedirect, effectiveRole)) {
      _loginTarget =
          '${RouteNames.login}?redirectTo=${Uri.encodeComponent(candidateRedirect)}&initialRole=$effectiveRole';
    } else {
      _loginTarget = RouteNames.login;
    }
  }

  void _onEmailConfirmedWithoutSession() async {
    await _resolveLoginTarget();
    if (!mounted) return;
    _isProcessed = true;
    setState(() {
      _isSuccess = true;
      _confirmedWithoutSession = true;
      _errorMessage = null;
    });
  }

  void _onSessionConfirmed(sb.Session session) async {
    final repository = ref.read(authRepositoryProvider);

    // Sync user and update profile non-blocking
    repository.handleConfirmedSession(session);
    await _resolveLoginTarget(session);

    if (!mounted) return;

    setState(() {
      _isSuccess = true;
      _confirmedWithoutSession = false;
      _errorMessage = null;
    });

    // Navigate to login after a brief smooth pause, or user can click button immediately
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        context.go(_loginTarget);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isSuccess) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    size: 44,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Email Verified!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  _confirmedWithoutSession
                      ? 'Your email address has been successfully verified. You can return to your original browser or sign in here to continue.'
                      : 'Your email address has been successfully verified. You can now log in to your account with your credentials.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => context.go(_loginTarget),
                    child: const Text(
                      'Continue to Login',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.error,
                    size: 44,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Confirmation Failed',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => context.go(RouteNames.login),
                    child: const Text(
                      'Back to Login',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 20),
            Text(
              'Verifying your email... Please wait.',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
