import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/delete-account/viewmodel/delete_account_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

/// The full-screen page with a pure white background taking up the entire display.[cite: 10]
class DeleteAccountPage extends StatelessWidget {
  const DeleteAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.lg),
            child: const PublicDeleteAccountCard(),
          ),
        ),
      ),
    );
  }
}

/// The actual deletion card centered on the screen.[cite: 10]
class PublicDeleteAccountCard extends ConsumerStatefulWidget {
  const PublicDeleteAccountCard({super.key});

  @override
  ConsumerState<PublicDeleteAccountCard> createState() =>
      _PublicDeleteAccountCardState();
}

class _PublicDeleteAccountCardState
    extends ConsumerState<PublicDeleteAccountCard> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isEmailEmpty = true;
  bool _isPasswordEmpty = true;

  // Track password visibility state locally
  bool _obscurePassword = true;

  // Track field error states manually[cite: 10]
  String? _emailError;
  String? _passwordError;

  String? _errorMessage;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_handleTextChanges);
    _passwordController.addListener(_handleTextChanges);
  }

  /// Manages active checking of text presence and clears active inline errors
  /// once the user begins correcting their input.[cite: 10]
  void _handleTextChanges() {
    setState(() {
      _isEmailEmpty = _emailController.text.trim().isEmpty;
      _isPasswordEmpty = _passwordController.text.trim().isEmpty;

      // Clear errors on typing so the UI doesn't look stuck with errors[cite: 10]
      if (!_isEmailEmpty) _emailError = null;
      if (!_isPasswordEmpty) _passwordError = null;
    });
  }

  @override
  void dispose() {
    _emailController.removeListener(_handleTextChanges);
    _passwordController.removeListener(_handleTextChanges);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Action button remains disabled if both fields don't have text or is loading
  bool get _canSubmit => !_isEmailEmpty && !_isPasswordEmpty;

  void _handleDeleteAccount() async {
    // 1. Form Validation Checks
    final emailValidationError = Validators.email(_emailController.text);
    final passwordValidationError = Validators.password(
      _passwordController.text,
    );

    if (emailValidationError != null || passwordValidationError != null) {
      setState(() {
        _emailError = emailValidationError;
        _passwordError = passwordValidationError;
      });
      return;
    }

    // Clear previous inline error/success messages
    setState(() {
      _emailError = null;
      _passwordError = null;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      // 2. Trigger deletion process
      final response = await ref
          .read(deleteAccountViewModelProvider.notifier)
          .verifyAndDeleteAccount(
            email: _emailController.text,
            password: _passwordController.text,
          );

      if (!mounted) return;

      if (response != null) {
        _emailController.clear();
        _passwordController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Your deletion request has been successfully processed.",
            ),
            backgroundColor: Colors.green,
          ),
        );

        context.go(RouteNames.landing);
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            e.message.toLowerCase().contains("invalid login credentials")
            ? "The password you entered is incorrect."
            : e.message;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            e.response?.data?['message']?.toString() ?? "Something went wrong";
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst("Exception: ", "");
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final deletionState = ref.watch(deleteAccountViewModelProvider);
    final isLoading = deletionState.isLoading;

    return Container(
      constraints: const BoxConstraints(maxWidth: 512),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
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
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "This action is irreversible and will result in the immediate termination of all services.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 20),

            // Info Warning Alert Box[cite: 10]
            Container(
              padding: const EdgeInsets.all(AppDimens.md),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.05),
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
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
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
            CustomInputBox(
              controller: _emailController,
              labelText: "Email Address",
              hintText: "Enter your account email",
              border: BorderSide(width: 1, color: AppColors.cardBorder),
              borderRadius: AppDimens.radiusMd,
              keyboardType: TextInputType.emailAddress,
              errorText: _emailError,
            ),
            const SizedBox(height: 16),

            CustomInputBox(
              controller: _passwordController,
              labelText: "Password",
              hintText: "Enter your current password",
              border: BorderSide(width: 1, color: AppColors.cardBorder),
              borderRadius: AppDimens.radiusMd,
              obscureText: _obscurePassword,
              postIconPath: _obscurePassword
                  ? Icons.visibility_off
                  : Icons.visibility,
              onPostIconTap: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
              errorText: _passwordError,
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            if (_successMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _successMessage!,
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Action Buttons
            _Actions(
              isLoading: isLoading,
              isEnabled: _canSubmit && !isLoading,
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
          onPressed: isLoading ? null : () => context.go('/'),
          child: const Text(
            "Cancel and Return Home",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
