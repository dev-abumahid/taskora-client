import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/services/storage_service.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_text_field.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class MobileForgotPasswordPage extends ConsumerStatefulWidget {
  final bool isRecovery;
  final String? recoveryCode;
  final String? tokenHash;
  final String? type;

  const MobileForgotPasswordPage({
    super.key,
    this.isRecovery = false,
    this.recoveryCode,
    this.tokenHash,
    this.type,
  });

  @override
  ConsumerState<MobileForgotPasswordPage> createState() =>
      _MobileForgotPasswordPageState();
}

class _MobileForgotPasswordPageState
    extends ConsumerState<MobileForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  bool _isLoading = false;

  bool _sessionReady = false;
  String? _sessionError;
  StreamSubscription<sb.AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    // Clear any lingering snackbars from previous pages (e.g. "Logged out successfully")
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
      }
    });

    if (widget.isRecovery) {
      _authSub = sb.Supabase.instance.client.auth.onAuthStateChange.listen(
        (data) {
          if (!mounted) return;
          if (data.session != null &&
              (data.event == sb.AuthChangeEvent.passwordRecovery ||
                  data.event == sb.AuthChangeEvent.signedIn ||
                  data.event == sb.AuthChangeEvent.tokenRefreshed ||
                  data.event == sb.AuthChangeEvent.userUpdated)) {
            setState(() {
              _sessionReady = true;
              _sessionError = null;
            });
          }
        },
        onError: (Object err) {
          if (!mounted) return;
          final msg = err is sb.AuthException
              ? err.message
              : 'Invalid or expired reset link.';
          setState(() => _sessionError = msg);
        },
      );

      _waitForRecoverySession();
    }
  }

  Future<void> _waitForRecoverySession() async {
    if (sb.Supabase.instance.client.auth.currentSession != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _sessionReady = true);
      });
      return;
    }

    String? code = widget.recoveryCode ?? Uri.base.queryParameters['code'];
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

    if (tokenHash != null && tokenHash.isNotEmpty) {
      await _verifyTokenHash(tokenHash, type);
      return;
    }

    if (code != null && code.isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      if (_sessionReady ||
          sb.Supabase.instance.client.auth.currentSession != null) {
        setState(() => _sessionReady = true);
        return;
      }
      await _exchangePkceCode(code);
      return;
    }

    if (!_sessionReady &&
        sb.Supabase.instance.client.auth.currentSession == null) {
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      if (!_sessionReady &&
          sb.Supabase.instance.client.auth.currentSession == null) {
        setState(() => _sessionError = 'Invalid or expired reset link.');
      }
    }
  }

  Future<void> _exchangePkceCode(String code) async {
    try {
      await sb.Supabase.instance.client.auth.exchangeCodeForSession(code);
      if (mounted) setState(() => _sessionReady = true);
    } on sb.AuthException catch (e) {
      if (sb.Supabase.instance.client.auth.currentSession != null) {
        if (mounted) setState(() => _sessionReady = true);
      } else {
        if (mounted) {
          setState(
            () => _sessionError = e.message.isNotEmpty
                ? e.message
                : 'Invalid or expired reset link.',
          );
        }
      }
    } catch (_) {
      if (sb.Supabase.instance.client.auth.currentSession != null) {
        if (mounted) setState(() => _sessionReady = true);
      } else {
        if (mounted)
          setState(() => _sessionError = 'Invalid or expired reset link.');
      }
    }
  }

  Future<void> _verifyTokenHash(String tokenHash, String? type) async {
    try {
      sb.OtpType parsedType;
      switch (type) {
        case 'signup':
          parsedType = sb.OtpType.signup;
          break;
        case 'magiclink':
          parsedType = sb.OtpType.magiclink;
          break;
        case 'recovery':
          parsedType = sb.OtpType.recovery;
          break;
        default:
          parsedType = sb.OtpType.email;
      }

      await sb.Supabase.instance.client.auth.verifyOTP(
        tokenHash: tokenHash,
        type: parsedType,
      );
      if (mounted) setState(() => _sessionReady = true);
    } on sb.AuthException catch (e) {
      if (sb.Supabase.instance.client.auth.currentSession != null) {
        if (mounted) setState(() => _sessionReady = true);
      } else {
        if (mounted) {
          setState(
            () => _sessionError = e.message.isNotEmpty
                ? e.message
                : 'Invalid or expired reset link.',
          );
        }
      }
    } catch (_) {
      if (sb.Supabase.instance.client.auth.currentSession != null) {
        if (mounted) setState(() => _sessionReady = true);
      } else {
        if (mounted)
          setState(() => _sessionError = 'Invalid or expired reset link.');
      }
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _emailController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onSendResetLink() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    ScaffoldMessenger.of(context).clearSnackBars();
    try {
      await ref
          .read(authViewmodelProvider.notifier)
          .forgotPassword(email: _emailController.text.trim());
      if (!mounted) return;
      final authState = ref.read(authViewmodelProvider);
      authState.when(
        data: (state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else {
            context.push('/check-email', extra: _emailController.text.trim());
          }
        },
        loading: () {},
        error: (err, _) {
          final errorMsg = err is sb.AuthException
              ? err.message
              : 'Failed to send reset link. Please try again.';
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      );
    } catch (e) {
      if (mounted) {
        final errorMsg = e is sb.AuthException
            ? e.message
            : 'Failed to send reset link. Please try again.';
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onUpdatePassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final user = sb.Supabase.instance.client.auth.currentUser;
      final appRole = _nonEmpty(user?.appMetadata['role'] as String?);
      final metaRole = _nonEmpty(user?.userMetadata?['role'] as String?);
      final storedRole = await StorageService.getUserRole();
      final role = appRole ?? metaRole ?? storedRole;

      await sb.Supabase.instance.client.auth.updateUser(
        sb.UserAttributes(password: _newPasswordController.text),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password has been updated successfully.'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );

      await sb.Supabase.instance.client.auth.signOut();

      if (!mounted) return;
      context.go(
        RouteNames.login,
        extra: {
          'initialRole': role == AppConstants.roleProvider
              ? 'provider'
              : 'seeker',
        },
      );
    } on sb.AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update password. Please try again.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String? _nonEmpty(String? value) =>
      (value != null && value.isNotEmpty) ? value : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: widget.isRecovery
            ? null
            : IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
                onPressed: () => context.pop(),
              ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.lg),
          child: widget.isRecovery
              ? _buildRecoveryForm()
              : _buildForgotPasswordForm(),
        ),
      ),
    );
  }

  Widget _buildForgotPasswordForm() {
    final isLoading = ref.watch(authViewmodelProvider).isLoading || _isLoading;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: AppDimens.md),
          // Logo
          Image.asset(
            'assets/logos/taskora_logo.png',
            fit: BoxFit.contain,
            height: 45,
          ),
          const SizedBox(height: AppDimens.lg),
          Text(
            'Reset Password',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimens.xs),
          const Text(
            "Enter your email and we'll send you a reset link.",
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppDimens.fontMd,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.xl),
          AuthTextField(
            controller: _emailController,
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _onSendResetLink(),
            validator: Validators.email,
          ),
          const SizedBox(height: AppDimens.xl),
          PrimaryButton(
            label: 'Send Reset Link',
            isLoading: isLoading,
            borderRadius: BorderRadius.circular(AppDimens.radiusFull),
            height: AppDimens.buttonHeight + AppDimens.xs,
            onPressed: _onSendResetLink,
          ),
          const SizedBox(height: AppDimens.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Already have an account? ',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppDimens.fontMd,
                ),
              ),
              GestureDetector(
                onTap: () => context.push(RouteNames.login),
                child: const Text(
                  'Sign in',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                    fontSize: AppDimens.fontMd,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryForm() {
    if (_sessionError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: AppDimens.md),
          Image.asset(
            'assets/logos/taskora_logo.png',
            fit: BoxFit.contain,
            height: 45,
          ),
          const SizedBox(height: AppDimens.lg),
          const Icon(Icons.error_outline, color: AppColors.error, size: 48),
          const SizedBox(height: AppDimens.md),
          Text(
            _sessionError!,
            style: const TextStyle(color: AppColors.error),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.xl),
          PrimaryButton(
            label: 'Request New Link',
            borderRadius: BorderRadius.circular(AppDimens.radiusFull),
            height: AppDimens.buttonHeight + AppDimens.xs,
            onPressed: () => context.go(RouteNames.forgotPassword),
          ),
        ],
      );
    }

    if (!_sessionReady) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: AppDimens.md),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(AppDimens.sm),
            child: Image.asset(
              'assets/logos/taskora_logo_blue.png',
              fit: BoxFit.contain,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppDimens.xl),
          const CircularProgressIndicator(),
          const SizedBox(height: AppDimens.md),
          const Text(
            'Verifying reset link…',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppDimens.fontMd,
            ),
          ),
        ],
      );
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: AppDimens.md),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(AppDimens.sm),
            child: Image.asset(
              'assets/logos/taskora_logo_blue.png',
              fit: BoxFit.contain,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppDimens.lg),
          Text(
            'Set New Password',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimens.xs),
          const Text(
            'Choose a strong password for your account.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppDimens.fontMd,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.xl),
          AuthTextField(
            controller: _newPasswordController,
            label: 'New Password',
            obscureText: _obscureNew,
            trailing: GestureDetector(
              onTap: () => setState(() => _obscureNew = !_obscureNew),
              child: Text(
                _obscureNew ? 'Show' : 'Hide',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: AppDimens.fontSmMd,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            textInputAction: TextInputAction.next,
            validator: (v) => Validators.password(v, 'New Password'),
          ),
          const SizedBox(height: AppDimens.md),
          AuthTextField(
            controller: _confirmPasswordController,
            label: 'Confirm New Password',
            obscureText: _obscureConfirm,
            trailing: GestureDetector(
              onTap: () => setState(() => _obscureConfirm = !_obscureConfirm),
              child: Text(
                _obscureConfirm ? 'Show' : 'Hide',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: AppDimens.fontSmMd,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _onUpdatePassword(),
            validator: (v) {
              if (v == null || v.isEmpty) {
                return 'Please confirm your password';
              }
              if (v != _newPasswordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: AppDimens.xl),
          PrimaryButton(
            label: 'Update Password',
            isLoading: _isLoading,
            borderRadius: BorderRadius.circular(AppDimens.radiusFull),
            height: AppDimens.buttonHeight + AppDimens.xs,
            onPressed: _onUpdatePassword,
          ),
        ],
      ),
    );
  }
}
