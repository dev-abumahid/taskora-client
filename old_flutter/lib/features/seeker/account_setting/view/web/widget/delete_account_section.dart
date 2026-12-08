import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/dialog/delete_account_dialog.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class DeleteAccountSection extends StatelessWidget {
  const DeleteAccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.lg,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.error, width: 1),
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimens.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.md,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppDimens.md,
            children: [
              const Icon(
                Icons.delete_forever_outlined,
                color: AppColors.error,
                size: 20,
              ),
              // Wrap the inner Column with Expanded so it respects the remaining width
              Expanded(
                child: Column(
                  spacing: 4,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Delete Account",
                      style: TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                        fontSize: AppDimens.md,
                      ),
                    ),
                    Text(
                      "Permanently delete your account and all associated information. This includes your profile, bookings, saved providers, payment history, and messages. This action cannot be undone.",
                      style: TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w400,
                        fontSize: AppDimens.fontSmMd,
                      ),
                      softWrap: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          PrimaryButton(
            label: "Delete Account",
            width: null,
            height: 40,
            isOutlined: true,
            textColor: AppColors.error,
            prefixIcon: Icons.delete_forever_outlined,
            onPressed: () {
              showDeleteAccountDialog(context);
            },
          ),
        ],
      ),
    );
  }
}
