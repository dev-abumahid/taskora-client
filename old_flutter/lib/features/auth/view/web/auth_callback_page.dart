import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/services/storage_service.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_background.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_card.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// Handles the Web OAuth callback redirect from Supabase (`/auth/callback`).
class AuthCallbackPage extends ConsumerStatefulWidget {
  final String? code;
  final String? error;

  const AuthCallbackPage({super.key, this.code, this.error});

  @override
  ConsumerState<AuthCallbackPage> createState() => _AuthCallbackPageState();
}

class _AuthCallbackPageState extends ConsumerState<AuthCallbackPage> {
  StreamSubscription<sb.AuthState>? _authSub;
  bool _isProcessed = false;

  @override
  void initState() {
    super.initState();

    _authSub = sb.Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if ((data.event == sb.AuthChangeEvent.signedIn ||
              data.event == sb.AuthChangeEvent.tokenRefreshed) &&
          data.session != null &&
          !_isProcessed &&
          mounted) {
        _isProcessed = true;
        _finalizeSession(data.session!);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleCallback();
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  Future<void> _handleCallback() async {
    final err =
        widget.error ??
        Uri.base.queryParameters['error_description'] ??
        Uri.base.queryParameters['error'];
    if (err != null && err.isNotEmpty) {
      await _failAndReturnToLogin(err);
      return;
    }

    final existingSession = sb.Supabase.instance.client.auth.currentSession;
    if (existingSession != null && !_isProcessed) {
      _isProcessed = true;
      await _finalizeSession(existingSession);
      return;
    }

    String? code = widget.code ?? Uri.base.queryParameters['code'];
    if ((code == null || code.isEmpty) && Uri.base.hasFragment) {
      try {
        code = Uri.parse(Uri.base.fragment).queryParameters['code'];
      } catch (_) {}
    }

    if (code != null && code.isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted || _isProcessed) return;

      final afterWait = sb.Supabase.instance.client.auth.currentSession;
      if (afterWait != null) {
        _isProcessed = true;
        await _finalizeSession(afterWait);
        return;
      }

      try {
        final response = await sb.Supabase.instance.client.auth
            .exchangeCodeForSession(code);
        final session = response.session;
        if (!_isProcessed && mounted) {
          _isProcessed = true;
          await _finalizeSession(session);
          return;
        }
      } on sb.AuthException catch (e) {
        if (!_isProcessed && mounted) {
          final session = sb.Supabase.instance.client.auth.currentSession;
          if (session != null) {
            _isProcessed = true;
            await _finalizeSession(session);
            return;
          }
          await _failAndReturnToLogin(e.message);
        }
        return;
      } catch (_) {
        if (!_isProcessed && mounted) {
          await _failAndReturnToLogin(
            'Unable to complete Google sign-in. Please try again.',
          );
        }
        return;
      }
    }

    if (!_isProcessed && mounted) {
      await _failAndReturnToLogin('Invalid or expired Google sign-in link.');
    }
  }

  Future<void> _finalizeSession(sb.Session session) async {
    final pendingRole = await StorageService.getPendingOAuthRole();
    final pendingRedirect = await StorageService.getPendingOAuthRedirectTo();
    final pendingRefCode = await StorageService.getPendingReferralCode();
    final pendingRefSource = await StorageService.getPendingReferralSource();

    if (!mounted) return;

    await ref
        .read(authViewmodelProvider.notifier)
        .completeGoogleCallbackSession(
          session: session,
          selectedRole: pendingRole,
          referralCode: pendingRefCode,
          referralSource: pendingRefSource,
        );

    if (!mounted) return;

    final state = ref.read(authViewmodelProvider).asData?.value;
    if (state == null) {
      await _failAndReturnToLogin('Google sign-in failed. Please try again.');
      return;
    }

    if (state.errorMessage != null) {
      await _failAndReturnToLogin(state.errorMessage!);
      return;
    }

    if (!state.isAuthenticated) {
      await _failAndReturnToLogin('Google sign-in could not be completed.');
      return;
    }

    final effectiveRole = state.authResponse!.user.role;
    final candidateRedirect =
        pendingRedirect ?? state.authResponse!.pendingRedirectTo;
    context.go(
      AuthRepository.resolvePostAuthDestination(
        redirectTo: candidateRedirect,
        role: effectiveRole,
      ),
    );
  }

  Future<void> _failAndReturnToLogin(String message) async {
    await StorageService.clearPendingOAuthContext();
    if (!mounted) return;
    ref.read(pendingSnackbarProvider.notifier).set(message, isError: true);
    context.go(RouteNames.login);
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackground(
      child: AuthCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            SizedBox(height: AppDimens.md),
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: AppDimens.lg),
            Text(
              'Signing you in with Google...',
              style: TextStyle(
                fontSize: AppDimens.fontLg,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: AppDimens.xs),
            Text(
              'Please wait while we finish setting up your session.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppDimens.fontMd,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: AppDimens.md),
          ],
        ),
      ),
    );
  }
}
