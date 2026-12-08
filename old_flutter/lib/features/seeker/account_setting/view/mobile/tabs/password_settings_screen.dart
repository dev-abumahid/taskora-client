import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../../../../app/theme/app_dimens.dart';
import '../../../../../../core/utils/validators.dart';
import '../../../../../auth/viewmodel/auth_repository.dart';
import '../../../../../../shared/widgets/custom_text_field.dart';
import '../../../../../../shared/widgets/primary_button.dart';
import '../../../../service/create_service/view/mobile/create_service_screen.dart';
import '../../../viewmodel/account_settings_viewmodel.dart';

class PasswordSettingsScreen extends ConsumerStatefulWidget {
  const PasswordSettingsScreen({super.key});

  @override
  ConsumerState<PasswordSettingsScreen> createState() =>
      _PasswordSettingsScreenState();
}

class _PasswordSettingsScreenState
    extends ConsumerState<PasswordSettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  late bool _isGoogleOnly;

  @override
  void initState() {
    super.initState();
    _isGoogleOnly = AuthRepository.isGoogleOnlyUser(
      sb.Supabase.instance.client.auth.currentUser,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isGoogleOnly) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppDimens.smMd),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    ),
                    child: const Text(
                      'You signed in with Google. Set a password below if you also want to sign in with email and password.',
                      style: TextStyle(
                        fontSize: AppDimens.fontSmMd,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.md),
                ],
                if (!_isGoogleOnly) ...[
                  // ── Current Password ────────────────────────────────────────
                  const FieldLabel(label: 'Current Password', isRequired: true),
                  const SizedBox(height: AppDimens.smMd),
                  CustomTextField(
                    controller: _currentPasswordCtrl,
                    hint: 'Enter current password',
                    obscureText: _obscureCurrent,
                    keyboardType: TextInputType.visiblePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureCurrent
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: AppColors.primary,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureCurrent = !_obscureCurrent;
                        });
                      },
                    ),
                    validator: (v) => Validators.password(v),
                  ),
                  const SizedBox(height: AppDimens.md),
                ],

                // ── New Password ────────────────────────────────────────────
                const FieldLabel(label: 'New Password', isRequired: true),
                const SizedBox(height: AppDimens.smMd),
                CustomTextField(
                  controller: _newPasswordCtrl,
                  hint: 'Enter new password',
                  obscureText: _obscureNew,
                  keyboardType: TextInputType.visiblePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNew ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.primary,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureNew = !_obscureNew;
                      });
                    },
                  ),
                  validator: (v) => Validators.password(v, 'New password'),
                ),
                const SizedBox(height: AppDimens.md),

                // ── Confirm Password ────────────────────────────────────────
                const FieldLabel(label: 'Confirm Password', isRequired: true),
                const SizedBox(height: AppDimens.smMd),
                CustomTextField(
                  controller: _confirmPasswordCtrl,
                  hint: 'Enter confirm password',
                  obscureText: _obscureConfirm,
                  keyboardType: TextInputType.visiblePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.primary,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirm = !_obscureConfirm;
                      });
                    },
                  ),
                  validator: (v) => Validators.password(v, 'Confirm password'),
                ),
                const SizedBox(height: AppDimens.md),

                // ── Submit Button ───────────────────────────────────────────
                PrimaryButton(
                  label: _isGoogleOnly ? 'Set Password' : 'Update',
                  isLoading: _isLoading,
                  onPressed: _isLoading ? () {} : _onUpdatePassword,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _onUpdatePassword() async {
    final isValid = _formKey.currentState?.validate();
    if (isValid == false) return;

    // Check current password and new password are not same.
    if (!_isGoogleOnly && _currentPasswordCtrl.text == _newPasswordCtrl.text) {
      _showSnackBar(
        context,
        'Current and new password can not be the same',
        color: Colors.red,
      );
      return;
    }

    // Check new password and confirm password are same.
    if (_newPasswordCtrl.text != _confirmPasswordCtrl.text) {
      _showSnackBar(context, 'Password does not matched.', color: Colors.red);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final isSuccess = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .changePassword(
            currentPassword: _isGoogleOnly ? '' : _currentPasswordCtrl.text,
            newPassword: _newPasswordCtrl.text,
            confirmPassword: _confirmPasswordCtrl.text,
          );

      if (!mounted) return;

      if (isSuccess == true) {
        final wasGoogleOnly = _isGoogleOnly;
        setState(() {
          _isGoogleOnly = false;
          _formKey.currentState?.reset();
          _currentPasswordCtrl.clear();
          _newPasswordCtrl.clear();
          _confirmPasswordCtrl.clear();
        });

        _showSnackBar(
          context,
          wasGoogleOnly
              ? 'Password set successfully.'
              : 'Password updated successfully.',
        );
      } else {
        _showSnackBar(
          context,
          'Current password is incorrect',
          color: Colors.red,
        );
      }
    } on sb.AuthApiException catch (e) {
      if (!mounted) return;
      final raw = e.message.toLowerCase();
      final isInvalidCred =
          !_isGoogleOnly &&
          (raw.contains('invalid login credentials') ||
              raw.contains('invalid_credentials'));
      _showSnackBar(
        context,
        isInvalidCred ? "Current password is not valid" : e.message,
        color: Colors.red,
      );
    } on sb.AuthException catch (e) {
      if (!mounted) return;
      _showSnackBar(context, e.message, color: Colors.red);
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(context, e.toString(), color: Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(
    BuildContext context,
    String msg, {
    Color color = Colors.green,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }
}
