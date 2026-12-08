import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

/// White rounded card that wraps all auth form content.
/// Padding and radius come from AppDimens — no magic numbers.
class AuthCard extends StatelessWidget {
  final Widget child;

  const AuthCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppDimens.contentMaxWidth + 60,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.xl2,
          vertical: AppDimens.xl2,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusXxl),
        ),
        child: child,
      ),
    );
  }
}
