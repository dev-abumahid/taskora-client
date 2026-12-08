import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class CardItem extends StatelessWidget {
  const CardItem({
    super.key,
    required this.isDefault,
    required this.lastFour,
    required this.expiry,
    required this.brand,
    required this.onDelete,
    this.isDeleting = false,
  });

  final bool isDefault;
  final String lastFour;
  final String expiry;
  final String brand;
  final VoidCallback onDelete;
  final bool isDeleting;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.cardBorder),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimens.sm),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Icon(Icons.credit_card, color: AppColors.primary),
          ),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$brand •••• $lastFour",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: AppDimens.fontMd,
                  ),
                ),
                Text(
                  "Expires $expiry",
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppDimens.fontSm,
                  ),
                ),
              ],
            ),
          ),
          if (isDefault)
            const Text("Default", style: TextStyle(color: AppColors.primary)),
          const SizedBox(width: AppDimens.sm),
          PrimaryButton(
            label: '',
            prefixIcon: Icons.delete_outline,
            isOutlined: true,
            isLoading: isDeleting,
            textColor: Colors.redAccent,
            borderSide: const BorderSide(color: Colors.redAccent),
            width: 38,
            height: 36,
            padding: EdgeInsets.zero,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
