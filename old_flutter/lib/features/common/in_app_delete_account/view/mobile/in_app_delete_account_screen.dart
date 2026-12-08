import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/core/extensions/snack_bar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_dimens.dart';
import '../../../../../core/utils/validators.dart';
import '../../../../../shared/widgets/custom_text_field.dart';
import '../../../../../shared/widgets/primary_button.dart';
import '../../../../auth/viewmodel/auth_repository.dart';
import '../../../../auth/viewmodel/auth_viewmodel.dart';
import '../../../../seeker/account_setting/viewmodel/profile_repo.dart';
import '../../../../seeker/service/create_service/view/mobile/create_service_screen.dart';

class InAppDeleteAccountScreen extends ConsumerStatefulWidget {
  const InAppDeleteAccountScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _InAppDeleteAccountState();
}

class _InAppDeleteAccountState extends ConsumerState<InAppDeleteAccountScreen> {
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final _passwordCtrl = TextEditingController();

  final _user = Supabase.instance.client.auth.currentUser;
  bool get _isGoogleOnly => AuthRepository.isGoogleOnlyUser(_user);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Delete Account'),
        leading: InkWell(
          child: Icon(Icons.arrow_back_ios_new_rounded),
          onTap: () => context.pop(),
        ),
      ),
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              Center(
                child: Column(
                  mainAxisSize: .min,
                  crossAxisAlignment: .center,
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.error.withValues(alpha: 0.1),
                      radius: 40,
                      child: Icon(
                        Icons.warning_rounded,
                        color: AppColors.error,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Delete your Account?',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),

              Container(
                decoration: BoxDecoration(
                  color: AppColors.textGrey100.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.textGrey100.withValues(alpha: 0.5),
                  ),
                ),
                padding: EdgeInsets.all(8),
                alignment: Alignment.center,
                child: Text(
                  'This action is permanent and cannot be undone. You will lose all your bookings, messages, and other data.',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    // ── Verification ────────────────────────────────────
                    FieldLabel(
                      label: _isGoogleOnly
                          ? 'Type DELETE to confirm'
                          : 'Password',
                      isRequired: true,
                    ),
                    const SizedBox(height: AppDimens.smMd),
                    CustomTextField(
                      controller: _passwordCtrl,
                      hint: _isGoogleOnly ? 'DELETE' : 'Enter password',
                      keyboardType: _isGoogleOnly
                          ? TextInputType.text
                          : TextInputType.visiblePassword,
                      validator: (v) => _isGoogleOnly
                          ? (v?.trim() == 'DELETE'
                              ? null
                              : 'Please type DELETE to confirm')
                          : Validators.password(v),
                    ),
                    const SizedBox(height: AppDimens.md),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              PrimaryButton(
                label: 'Delete Account',
                isLoading: _isLoading,
                color: AppColors.error,
                onPressed: () => _validatePassword(),
              ),

              const SizedBox(height: 20),

              PrimaryButton(
                label: 'Cancel',
                isOutlined: true,
                textColor: AppColors.textGrey100,
                color: AppColors.textGrey100,
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _validatePassword() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (isValid == false) return;

    if (_isGoogleOnly) {
      await _deleteAccount();
      return;
    }

    final email = _user?.email;
    final phone = _user?.phone;

    try {
      if (email != null) {
        await _signInWithEmailAndPassword(email, _passwordCtrl.text);
        return;
      }

      if (phone != null) {
        await _signInWithPhoneAndPassword(phone, _passwordCtrl.text);
        return;
      }

      if (email == null && phone == null) {
        if (mounted) {
          context.showError('Unable to verify user credentials.');
        }
      }
    } catch (e) {
      if (mounted) {
        context.showError('Password incorrect. Please try again.');
      }
    }
  }

  // ── Sign in with email and password ─────────────────────────────────────────────
  Future<void> _signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    setState(() => _isLoading = true);

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      log('Sign in with email and password response: $response');
      setState(() => _isLoading = false);

      if (response.user != null) await _deleteAccount();
    } catch (e) {
      if (mounted) {
        context.showError('Password incorrect. Please try again.');
      }

      setState(() => _isLoading = false);
    }
  }

  // ── Sign in with phone and password ─────────────────────────────────────────────
  Future<void> _signInWithPhoneAndPassword(
    String phone,
    String password,
  ) async {
    setState(() => _isLoading = true);

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        phone: phone,
        password: password,
      );

      setState(() => _isLoading = false);

      log('Sign in with phone and password response: $response');
      if (response.user != null) await _deleteAccount();
    } catch (e) {
      if (mounted) {
        context.showError('Password incorrect. Please try again.');
      }

      setState(() => _isLoading = false);
    }
  }

  // ── Delete Account ─────────────────────────────────────────────
  Future<void> _deleteAccount() async {
    setState(() => _isLoading = true);

    try {
      final response = await ref.read(profileRepoProvider).delete();

      response.fold(
        (l) {
          if (mounted) {
            setState(() => _isLoading = false);
            context.showError(l.message);
          }
        },
        (r) async {
          context.showSuccess(r.message ?? 'Account deleted successfully.');

          setState(() => _isLoading = false);

          await ref.read(authViewmodelProvider.notifier).logout();
          if (mounted) context.go('/login');
        },
      );
    } catch (error) {
      if (mounted) context.showError('Error deleting account: $error');

      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();

    super.dispose();
  }
}
