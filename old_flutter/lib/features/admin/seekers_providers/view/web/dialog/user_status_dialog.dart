import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

Future<bool?> showUserStatusDialog(
  BuildContext context, {
  required bool currentlyActive,
  required String userName,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) =>
        UserStatusDialog(currentlyActive: currentlyActive, userName: userName),
  );
}

class UserStatusDialog extends StatelessWidget {
  final bool currentlyActive;
  final String userName;

  const UserStatusDialog({
    super.key,
    required this.currentlyActive,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final actionText = currentlyActive ? "Deactivate" : "Reactivate";
    final color = currentlyActive ? AppColors.error : AppColors.primary;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      title: Text(
        "$actionText User",
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: 400,
        child: Text(
          "Are you sure you want to $actionText the account for $userName? This action can be reversed later.",
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text(
            "Cancel",
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: AppDimens.sm),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.lg,
              vertical: AppDimens.md,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            ),
          ),
          child: Text(actionText),
        ),
      ],
      actionsPadding: const EdgeInsets.all(AppDimens.md),
    );
  }
}
