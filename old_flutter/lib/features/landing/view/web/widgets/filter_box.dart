import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

/// A bordered container box used in the filter row of BrowseServicesPage.
/// Provides consistent height (52) and padding for filter inputs and dropdowns.
class FilterBox extends StatelessWidget {
  final Widget child;

  const FilterBox({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.cardBorder),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Align(alignment: Alignment.centerLeft, child: child),
    );
  }
}
