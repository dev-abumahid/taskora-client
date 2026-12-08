import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/delete-account/viewmodel/delete_account_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showDeleteAccountDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppDimens.mdLg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 512),
        child: const DeleteYourAccountDialog(),
      ),
    ),
  );
}

class DeleteYourAccountDialog extends ConsumerStatefulWidget {
  const DeleteYourAccountDialog({super.key});

  @override
  ConsumerState<DeleteYourAccountDialog> createState() =>
      _DeleteYourAccountDialogState();
}

class _DeleteYourAccountDialogState
    extends ConsumerState<DeleteYourAccountDialog> {
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordEmpty = true;

  // Password hide/show state
  bool _obscurePassword = true;

  // Custom states to handle validation explicitly on button click
  String? _passwordError;
  String? _errorMessage;
  bool get _isGoogleOnly =>
      AuthRepository.isGoogleOnlyUser(Supabase.instance.client.auth.currentUser);

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_handleTextChanges);
  }

  /// Listens to text modifications to toggle button disable state
  /// and automatically clear error visual states when editing starts.
  void _handleTextChanges() {
    setState(() {
      _isPasswordEmpty = _passwordController.text.trim().isEmpty;

      // Clear the custom inline error text once user starts typing/correcting
      if (!_isPasswordEmpty) {
        _passwordError = null;
      }
    });
  }

  @override
  void dispose() {
    _passwordController.removeListener(_handleTextChanges);
    _passwordController.dispose();
    super.dispose();
  }

  void _handleDeleteAccount() async {
    final validationResult = _isGoogleOnly
        ? (_passwordController.text.trim() == 'DELETE'
            ? null
            : 'Please type DELETE to confirm')
        : Validators.password(_passwordController.text);
    if (validationResult != null) {
      setState(() {
        _passwordError = validationResult;
      });
      return;
    }

    setState(() {
      _passwordError = null;
      _errorMessage = null;
    });

    try {
      final currentUserEmail = Supabase.instance.client.auth.currentUser?.email;

      final response = await ref
          .read(deleteAccountViewModelProvider.notifier)
          .verifyAndDeleteAccount(
            email: currentUserEmail,
            password: _passwordController.text,
            skipPasswordVerification: _isGoogleOnly,
          );

      if (response != null && mounted) {
        context.go(RouteNames.landing);
      } else if (mounted) {
        final state = ref.read(deleteAccountViewModelProvider);
        setState(() {
          _errorMessage = state.error is AuthException
              ? (state.error as AuthException).message
              : "Something went wrong.";
        });
      }
    } on DioException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage =
              e.response?.data?['message'] ??
              "An unexpected network error occurred.";
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Something went wrong.";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final deletionState = ref.watch(deleteAccountViewModelProvider);
    final isLoading = deletionState.isLoading;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(AppDimens.md),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimens.sm),
                ),
                child: const Icon(
                  Icons.warning_amber_outlined,
                  color: AppColors.error,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Delete Your Account",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "This action is irreversible and will result in the immediate termination of all services.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Info Alert Box
            Container(
              padding: const EdgeInsets.all(AppDimens.md),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                border: const Border(
                  left: BorderSide(color: AppColors.error, width: 4),
                ),
                borderRadius: BorderRadius.circular(AppDimens.sm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "What happens next?",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "• All active bookings and historical logs will be purged.",
                  ),
                  Text(
                    "• User profile, preferences, and data points will be permanently deleted.",
                  ),
                  Text(
                    "• Associated billing methods will be archived for tax purposes only.",
                  ),
                  Text("• You will lose access to the portal immediately."),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Verification Field (Password or DELETE confirmation for Google-only)
            CustomInputBox(
              controller: _passwordController,
              labelText: _isGoogleOnly
                  ? "Type DELETE to confirm"
                  : "Verify Password",
              hintText: _isGoogleOnly
                  ? "DELETE"
                  : "Enter your current password",
              obscureText: _isGoogleOnly ? false : _obscurePassword,
              border: BorderSide(width: 1, color: AppColors.cardBorder),
              borderRadius: AppDimens.radiusMd,
              postIconPath: _isGoogleOnly
                  ? null
                  : (_obscurePassword
                      ? Icons.visibility_off
                      : Icons.visibility),
              onPostIconTap: _isGoogleOnly
                  ? null
                  : () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
              errorText: _passwordError,
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: const TextStyle(color: AppColors.error, fontSize: 13),
              ),
            ],

            const SizedBox(height: 24),

            _Actions(
              isLoading: isLoading,
              isEnabled: !_isPasswordEmpty && !isLoading,
              onDeletePressed: _handleDeleteAccount,
            ),
          ],
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  final bool isLoading;
  final bool isEnabled;
  final VoidCallback onDeletePressed;

  const _Actions({
    required this.isLoading,
    required this.isEnabled,
    required this.onDeletePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimens.md,
      children: [
        PrimaryButton(
          label: "Permanently Delete Account",
          isLoading: isLoading,
          onPressed: isEnabled ? onDeletePressed : () {},
          color: isEnabled ? AppColors.error : Colors.grey.shade300,
        ),
        TextButton(
          onPressed: isLoading ? null : () => context.pop(false),
          child: const Text(
            "Keep My Account",
            style: TextStyle(color: Colors.grey),
          ),
        ),
      ],
    );
  }
}
