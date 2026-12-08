import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

/// Destination metadata for [MobileBottomNavBar].
class MobileNavDestination {
  final String iconPath;
  final String label;

  const MobileNavDestination({
    required this.iconPath,
    required this.label,
  });
}

/// Shared high-contrast bottom navigation bar used by mobile shells.
class MobileBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<MobileNavDestination> destinations;

  const MobileBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  TextStyle _tabStyle(bool selected) {
    return GoogleFonts.inter(
      color: selected ? AppColors.primary : AppColors.textSecondary,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      fontSize: AppDimens.fontSm,
    );
  }

  Widget _navigationIcon(String iconPath, bool selected) {
    return SvgPicture.asset(
      iconPath,
      width: AppDimens.iconLg,
      height: AppDimens.iconLg,
      colorFilter: ColorFilter.mode(
        selected ? AppColors.primary : AppColors.textSecondary,
        BlendMode.srcIn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          height: 68,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          indicatorColor: AppColors.primaryLight,
          selectedIndex: currentIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: onDestinationSelected,
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
            return _tabStyle(states.contains(WidgetState.selected));
          }),
          destinations: [
            for (final item in destinations)
              NavigationDestination(
                icon: _navigationIcon(item.iconPath, false),
                selectedIcon: _navigationIcon(item.iconPath, true),
                label: item.label,
              ),
          ],
        ),
      ),
    );
  }
}
