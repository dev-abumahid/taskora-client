import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

/// The two roles a user can register / sign in as.
enum AuthRole { seeker, provider }

/// A segmented-control style tab selector for the Login and Signup screens.
/// Tray: AppColors.primaryNew. Selected tab: white pill with primaryNew text.
/// Unselected tab: transparent on tray with white text.
///
/// Usage:
/// ```dart
/// AuthRoleSelector(
///   selectedRole: _role,
///   onRoleChanged: (r) => setState(() => _role = r),
/// )
/// ```
class AuthRoleSelector extends StatelessWidget {
  final AuthRole selectedRole;
  final ValueChanged<AuthRole> onRoleChanged;

  const AuthRoleSelector({
    super.key,
    required this.selectedRole,
    required this.onRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primaryNew,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNew.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Tab(
              label: 'Seeker',
              isSelected: selectedRole == AuthRole.seeker,
              onTap: () => onRoleChanged(AuthRole.seeker),
            ),
            const SizedBox(width: 4),
            _Tab(
              label: 'Provider',
              isSelected: selectedRole == AuthRole.provider,
              onTap: () => onRoleChanged(AuthRole.provider),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.isSelected;
    final bgColor = isSelected
        ? AppColors.surface
        : (_isHovered
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.transparent);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.xl,
            vertical: AppDimens.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              style: TextStyle(
                fontSize: AppDimens.fontMd,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? AppColors.primaryNew : AppColors.textWhite,
              ),
              child: Text(widget.label),
            ),
          ),
        ),
      ),
    );
  }
}
