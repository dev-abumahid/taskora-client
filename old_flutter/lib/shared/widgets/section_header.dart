import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

/// Reusable section header with a highlighted word in accent color.
///
/// Optionally shows a "View All" pill button on the top-right when
/// [showViewAll] is true and [viewAllRoute] is provided.
///
/// Usage:
/// ```dart
/// SectionHeader(
///   title: 'Popular ',
///   highlightedWord: 'Categories',
///   subtitle: 'Browse the most in-demand services',
///   alignment: CrossAxisAlignment.start,
///   showViewAll: true,
///   viewAllRoute: RouteNames.categories,
/// )
/// ```
class SectionHeader extends StatelessWidget {
  final String title;
  final String? highlightedWord;
  final String? subtitle;
  final CrossAxisAlignment alignment;

  /// When true a "View All" pill is shown at the top-right of the header row.
  final bool showViewAll;

  /// The route path to navigate to when "View All" is tapped.
  /// Required when [showViewAll] is true.
  final String? viewAllRoute;

  /// Whether to show a left-aligned back arrow next to the title.
  final bool showBackButton;

  /// Callback when the back button is pressed. Defaults to `context.pop()`.
  final VoidCallback? onBack;

  const SectionHeader({
    super.key,
    required this.title,
    this.highlightedWord,
    this.subtitle,
    this.alignment = CrossAxisAlignment.center,
    this.showViewAll = false,
    this.viewAllRoute,
    this.showBackButton = false,
    this.onBack,
  }) : assert(
         !showViewAll || viewAllRoute != null,
         'viewAllRoute must be provided when showViewAll is true',
       );

  @override
  Widget build(BuildContext context) {
    final titleWidget = RichText(
      textAlign: alignment == CrossAxisAlignment.center
          ? TextAlign.center
          : TextAlign.start,
      text: TextSpan(
        style: const TextStyle(
          fontSize: AppDimens.fontXl4,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          height: 1.3,
        ),
        children: [
          TextSpan(text: title),
          if (highlightedWord != null)
            TextSpan(
              text: highlightedWord,
              style: const TextStyle(color: AppColors.accent),
            ),
        ],
      ),
    );

    Widget headerRow;
    if (showBackButton) {
      headerRow = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppDimens.md),
            child: InkWell(
              onTap: () {
                if (onBack != null) {
                  onBack!();
                } else {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/');
                  }
                }
              },
              borderRadius: BorderRadius.circular(AppDimens.radiusFull),
              child: const Padding(
                padding: EdgeInsets.all(AppDimens.xs),
                child: Icon(
                  Icons.arrow_back,
                  size: 28,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          Flexible(child: titleWidget),
        ],
      );
    } else {
      headerRow = titleWidget;
    }

    final titleSubtitleColumn = Column(
      crossAxisAlignment: alignment,
      children: [
        headerRow,
        if (subtitle != null) ...[
          const SizedBox(height: AppDimens.sm),
          Text(
            subtitle!,
            textAlign: alignment == CrossAxisAlignment.center
                ? TextAlign.center
                : TextAlign.start,
            style: const TextStyle(
              fontSize: AppDimens.fontLg,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ],
    );

    // If showViewAll is false (or center-aligned), just return the column.
    if (!showViewAll || viewAllRoute == null) {
      return titleSubtitleColumn;
    }

    // Otherwise wrap the title+subtitle with a Row that has View All on the right.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: titleSubtitleColumn),
        const SizedBox(width: AppDimens.md),
        GestureDetector(
          onTap: () => context.go(viewAllRoute!),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.md,
              vertical: AppDimens.xs,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.cardBorder),
              borderRadius: BorderRadius.circular(AppDimens.radiusFull),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'View All',
                  style: TextStyle(
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
