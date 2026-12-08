import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/form_box.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/viewmodel/account_settings_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

class PasswordTabView extends ConsumerStatefulWidget {
  const PasswordTabView({super.key});

  @override
  ConsumerState<PasswordTabView> createState() => _PasswordTabViewState();
}

class _PasswordTabViewState extends ConsumerState<PasswordTabView> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmNewPasswordController = TextEditingController();

  String? _currentpasswordError;
  String? _newPasswordError;
  String? _confirmNewPasswordError;

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isGoogleOnly = false;
  bool _isLoading = false;

  DateTime? _lastPasswordChanged;

  @override
  void initState() {
    super.initState();
    _isGoogleOnly = AuthRepository.isGoogleOnlyUser(
      sb.Supabase.instance.client.auth.currentUser,
    );
    _loadLastChanged();
  }

  Future<void> _loadLastChanged() async {
    try {
      final response = await sb.Supabase.instance.client.auth.getUser();
      final user = response.user;

      if (user != null) {
        final isGoogleOnly = AuthRepository.isGoogleOnlyUser(user);
        String? raw = user.userMetadata?['password_changed_at'] as String?;
        if (raw == null &&
            user.identities != null &&
            user.identities!.isNotEmpty) {
          try {
            final emailIdentity = user.identities!.firstWhere(
              (identity) => identity.provider == 'email',
            );
            raw = emailIdentity.updatedAt;
          } catch (_) {}
        }
        raw ??= user.updatedAt;

        if (mounted) {
          setState(() {
            _isGoogleOnly = isGoogleOnly;
            if (raw != null) {
              _lastPasswordChanged = DateTime.tryParse(raw)?.toLocal();
            }
          });
        }
      }
    } catch (_) {}
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour < 12 ? 'AM' : 'PM';
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour:$minute $ampm';
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null || !messenger.mounted) return;
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: isError ? Colors.red : null,
          ),
        );
    });
  }

  Future<void> _validateForm() async {
    if (_isLoading) return;
    setState(() {
      _currentpasswordError = (!_isGoogleOnly && _currentPasswordController.text.isEmpty)
          ? "Current password is required"
          : null;

      _newPasswordError = Validators.password(
        _newPasswordController.text,
        'New Password',
      );

      if (_confirmNewPasswordController.text != _newPasswordController.text) {
        _confirmNewPasswordError = "Passwords do not match";
      } else {
        _confirmNewPasswordError = null;
      }
    });

    if (_currentpasswordError == null &&
        _newPasswordError == null &&
        _confirmNewPasswordError == null) {
      setState(() => _isLoading = true);
      try {
        await ref
            .read(accountSettingsViewModelProvider.notifier)
            .changePassword(
              currentPassword: _isGoogleOnly
                  ? ''
                  : _currentPasswordController.text,
              newPassword: _newPasswordController.text,
              confirmPassword: _confirmNewPasswordController.text,
            );

        if (!mounted) return;

        final wasGoogleOnly = _isGoogleOnly;
        setState(() => _isGoogleOnly = false);
        _showMessage(
          wasGoogleOnly
              ? "Password set successfully"
              : "Password updated successfully",
        );
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmNewPasswordController.clear();
        await _loadLastChanged();
      } on sb.AuthApiException catch (e) {
        if (!mounted) return;
        final raw = e.message.toLowerCase();
        final isInvalidCred =
            !_isGoogleOnly &&
            (raw.contains('invalid login credentials') ||
                raw.contains('invalid_credentials'));
        _showMessage(
          isInvalidCred ? "Current password is not valid" : e.message,
          isError: true,
        );
      } on sb.AuthException catch (e) {
        if (!mounted) return;
        _showMessage(e.message, isError: true);
      } catch (e) {
        if (!mounted) return;
        _showMessage(e.toString(), isError: true);
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _isLoading;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppDimens.xl),
      child: Align(
        alignment: Alignment.topLeft,
        child: FormBox(
          title: "Password & Security",
          child: Column(
            spacing: AppDimens.smMd,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            if (_lastPasswordChanged != null)
              Row(
                children: [
                  const Icon(
                    Icons.history_rounded,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Last changed: ${_formatDate(_lastPasswordChanged!)}',
                    style: const TextStyle(
                      fontSize: AppDimens.fontSmMd,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            if (_isGoogleOnly)
              Container(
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
            if (!_isGoogleOnly)
              CustomInputBox(
                controller: _currentPasswordController,
                labelText: "Current Password",
                hintText: "Enter Current Password",
                errorText: _currentpasswordError,
                obscureText: _obscureCurrent,
                postIconPath: _obscureCurrent
                    ? Icons.visibility_off
                    : Icons.visibility,
                onPostIconTap: () =>
                    setState(() => _obscureCurrent = !_obscureCurrent),
                onChanged: (val) => setState(() => _currentpasswordError = null),
                border: BorderSide(width: 1, color: AppColors.cardBorder),
              ),
            CustomInputBox(
              controller: _newPasswordController,
              labelText: "New Password",
              hintText: "Enter New Password",
              errorText: _newPasswordError,
              isRequired: true,
              obscureText: _obscureNew,
              postIconPath: _obscureNew
                  ? Icons.visibility_off
                  : Icons.visibility,
              onPostIconTap: () => setState(() => _obscureNew = !_obscureNew),
              onChanged: (val) => setState(() => _newPasswordError = null),
              border: BorderSide(width: 1, color: AppColors.cardBorder),
            ),
            Text(
              "Atleast one character, combination of letters and numbers with minimum 8",
              style: TextStyle(
                fontSize: AppDimens.fontSmMd,
                color: AppColors.warning,
                fontWeight: FontWeight.w400,
              ),
            ),
            CustomInputBox(
              controller: _confirmNewPasswordController,
              labelText: "Confirm New Password",
              hintText: "Re-enter New Password",
              errorText: _confirmNewPasswordError,
              isRequired: true,
              obscureText: _obscureConfirm,
              postIconPath: _obscureConfirm
                  ? Icons.visibility_off
                  : Icons.visibility,
              onPostIconTap: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
              onChanged: (val) =>
                  setState(() => _confirmNewPasswordError = null),
              border: BorderSide(width: 1, color: AppColors.cardBorder),
            ),

            SizedBox(height: AppDimens.sm),
            Row(
              children: [
                PrimaryButton(
                  width: 250,
                  height: 50,
                  label: _isGoogleOnly ? "Set Password" : "Update Password",
                  isLoading: isLoading,
                  onPressed: _validateForm,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  }
}
