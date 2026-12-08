import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

/// A standalone custom tab bar that requires an external [TabController].
class CustomTabBar extends StatelessWidget {
  final TabController controller;
  final List<String> tabs;
  final List<Color>? tabColors;
  final ValueChanged<int>? onTap;
  final EdgeInsetsGeometry? padding;

  const CustomTabBar({
    super.key,
    required this.controller,
    required this.tabs,
    this.tabColors,
    this.onTap,
    this.padding,
  }) : assert(tabColors == null || tabColors.length == tabs.length);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Padding(
          padding:
              padding ??
              const EdgeInsets.symmetric(
                horizontal: AppDimens.screenHPadding,
                vertical: AppDimens.md,
              ),
          child: SingleChildScrollView(
            scrollDirection: .horizontal,
            child: Row(
              children: List.generate(tabs.length, (index) {
                final isSelected = controller.index == index;
                final activeColor = tabColors?[index];
                final hasCustomColor = activeColor != null;
                final isBrightColor =
                    hasCustomColor && activeColor.computeLuminance() > 0.45;

                final Color bgColor;
                final Color borderColor;
                final Color textColor;

                if (hasCustomColor) {
                  final readableAccent = isBrightColor
                      ? Color.lerp(activeColor, Colors.black, 0.35)!
                      : activeColor;
                  bgColor = isSelected
                      ? activeColor
                      : activeColor.withValues(alpha: 0.09);
                  borderColor = isSelected
                      ? activeColor
                      : activeColor.withValues(alpha: 0.55);
                  textColor = isSelected
                      ? (isBrightColor ? AppColors.textPrimary : Colors.white)
                      : readableAccent;
                } else {
                  bgColor = isSelected ? AppColors.primary : Colors.white;
                  borderColor = isSelected
                      ? AppColors.primary
                      : AppColors.cardBorder;
                  textColor = isSelected
                      ? Colors.white
                      : AppColors.textSecondary;
                }

                return Padding(
                  padding: EdgeInsets.only(
                    right: index == tabs.length - 1 ? 0 : AppDimens.sm,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      controller.animateTo(index);
                      onTap?.call(index);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 15,
                      ),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusFull,
                        ),
                        border: Border.all(
                          color: borderColor,
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        tabs[index],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
