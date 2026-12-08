import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/dialog/phone_otp_dialog.dart';

/// Phone number input field with a fixed Australia (+61) country code prefix.
/// No country code picker — Australia is the only supported country.
class PhoneInputField extends ConsumerWidget {
  // selectedCode and onCodeChanged are kept for API compatibility but ignored.
  // The code is always hardcoded to +61 (Australia).
  final String selectedCode;
  final ValueChanged<String> onCodeChanged;
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final String label;
  final TextStyle labelStyle;
  final bool? isVerified;
  final bool isRequired;
  final ValueChanged<bool>? onVerificationChanged;
  final VoidCallback? onVerification;

  const PhoneInputField({
    super.key,
    this.selectedCode = '+61',
    required this.onCodeChanged,
    required this.controller,
    this.errorText,
    this.onChanged,
    this.label = 'Phone Number',
    this.isVerified,
    this.isRequired = false,
    this.onVerificationChanged,
    this.onVerification,
    this.labelStyle = const TextStyle(
      fontSize: AppDimens.fontMd,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
    ),
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 6,
          children: [
            Text(label, style: labelStyle),
            if (isRequired)
              const Text("*", style: TextStyle(color: Color(0xFFE62F2F))),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppDimens.xs),
          Text(
            errorText!,
            style: const TextStyle(
              color: AppColors.error,
              fontSize: AppDimens.fontSm,
            ),
          ),
        ],
        const SizedBox(height: AppDimens.xs),
        Container(
          height: AppDimens.inputHeight,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            border: Border.all(
              color: errorText != null ? AppColors.error : AppColors.cardBorder,
            ),
          ),
          child: Row(
            children: [
              // ── Static Australia +61 prefix ──────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppDimens.smMd),
                decoration: const BoxDecoration(
                  border: Border(
                    right: BorderSide(color: AppColors.cardBorder),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🇦🇺', style: TextStyle(fontSize: 16)),
                    SizedBox(width: 6),
                    Text(
                      '+61',
                      style: TextStyle(
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Digits input ─────────────────────────────────────────────
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    hintText: '400 000 000',
                    hintStyle: TextStyle(
                      color: AppColors.textHint,
                      fontSize: AppDimens.fontMd,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppDimens.smMd,
                    ),
                    isDense: true,
                  ),
                  onChanged: onChanged,
                ),
              ),

              // ── Verification Status / Button ─────────────────────────────
              if (isVerified != null)
                Padding(
                  padding: const EdgeInsets.only(right: AppDimens.xs),
                  child: isVerified!
                      ? const Icon(Icons.verified, color: AppColors.primary)
                      : TextButton(
                          onPressed: onVerification,
                          child: const Text(
                            "Verify",
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
