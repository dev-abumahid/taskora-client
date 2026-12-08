import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/company_logo.dart';

const _headerBlue = Color(0xFF0874F8);
const _headerText = Color(0xFF041256);

class WebNavBar extends StatelessWidget {
  final bool isTransparent;

  /// When true, text/icons use dark colour (for light backgrounds).
  final bool isLight;

  /// Optional explicit background colour — overrides isTransparent / isLight.
  final Color? backgroundColor;
  final VoidCallback? onMenuPressed;
  final bool hideRequestService;

  const WebNavBar({
    super.key,
    this.isTransparent = false,
    this.isLight = false,
    this.backgroundColor,
    this.onMenuPressed,
    this.hideRequestService = false,
  });

  static bool prefersDrawer(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 1152;

  @override
  Widget build(BuildContext context) {
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final useMenu =
        LayoutUtils.isMobileOrTablet(context) ||
        (prefersDrawer(context) &&
            Scaffold.maybeOf(context)?.hasDrawer == true);
    final compactDesktop = !useMenu && viewportWidth < 1280;
    final tightDesktop = !useMenu && viewportWidth < 1100;

    final Color textColor = _headerText;
    final iconColor = _headerText;
    final double linkHPad = tightDesktop
        ? 4.0
        : compactDesktop
        ? 7.0
        : 10.0;
    final double linkGap = tightDesktop
        ? 2.0
        : compactDesktop
        ? 8.0
        : 14.0;

    return Container(
      height: AppDimens.webNavHeight,
      padding: EdgeInsets.symmetric(
        horizontal: useMenu
            ? 20.0
            : tightDesktop
            ? 16.0
            : compactDesktop
            ? 24.0
            : 48.0,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: !isTransparent && backgroundColor == null
            ? Border(bottom: BorderSide(color: AppColors.divider, width: 1))
            : null,
      ),
      child: Row(
        children: [
          // Hamburger Menu Trigger for Mobile/Tablet to view navigation sidebar options
          if (useMenu) ...[
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed:
                  onMenuPressed ??
                  () {
                    Scaffold.of(context).openDrawer();
                  },
              icon: Icon(Icons.menu, color: iconColor, size: 26),
            ),
            const SizedBox(width: AppDimens.sm),
          ],

          SelectionContainer.disabled(
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => context.go(AppRoutes.home),
                child: CompanyLogo(
                  isTransparent: isTransparent,
                  isTextBlack: !isTransparent,
                  iconSize: useMenu
                      ? 32
                      : tightDesktop
                      ? 40
                      : 48,
                ),
              ),
            ),
          ),

          // Core Navigation Links (Desktop Only)
          if (!useMenu) ...[
            SizedBox(
              width: tightDesktop
                  ? 10.0
                  : compactDesktop
                  ? 18.0
                  : 28.0,
            ),
            if (!hideRequestService) ...[
              _NavActionButton(
                label: 'Request a Service',
                onPressed: () => context.go(AppRoutes.postTask),
                color: _headerBlue,
                textColor: AppColors.textWhite,
                prefixIcon: Icons.edit_note_rounded,
                horizontalPadding: tightDesktop
                    ? 10
                    : compactDesktop
                    ? 14
                    : 18,
                fontSize: tightDesktop ? 12 : 13,
              ),
              SizedBox(
                width: tightDesktop
                    ? 6.0
                    : compactDesktop
                    ? 10.0
                    : 16.0,
              ),
            ],
            _NavLink(
              label: 'Categories',
              textColor: textColor,
              isActive:
                  GoRouterState.of(context).uri.path == AppRoutes.categories,
              onTap: () => context.go(AppRoutes.categories),
              fontSize: tightDesktop ? 12 : 13,
              horizontalPadding: linkHPad,
            ),
            SizedBox(width: linkGap),
            _NavLink(
              label: 'Explore Services',
              textColor: textColor,
              isActive:
                  GoRouterState.of(context).uri.path ==
                  AppRoutes.browseServices,
              onTap: () => context.go(AppRoutes.browseServices),
              fontSize: tightDesktop ? 12 : 13,
              horizontalPadding: linkHPad,
            ),
            SizedBox(width: linkGap),
            _NavLink(
              label: 'How it Works',
              textColor: textColor,
              isActive:
                  GoRouterState.of(context).uri.path == AppRoutes.howItWorks,
              onTap: () => context.go(AppRoutes.howItWorks),
              fontSize: tightDesktop ? 12 : 13,
              horizontalPadding: linkHPad,
            ),
            SizedBox(width: linkGap),
            _NavLink(
              label: 'Referral',
              textColor: textColor,
              isActive:
                  GoRouterState.of(context).uri.path ==
                  AppRoutes.referralProgram,
              onTap: () => context.go(AppRoutes.referralProgram),
              fontSize: tightDesktop ? 12 : 13,
              horizontalPadding: linkHPad,
            ),
          ],

          const Spacer(),

          SelectionContainer.disabled(
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => context.go(AppRoutes.login),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: useMenu
                        ? AppDimens.xs
                        : tightDesktop
                        ? 6
                        : 10,
                    vertical: 8,
                  ),
                  child: Text(
                    'Login',
                    style: ReferralFonts.roboto(
                      fontSize: (useMenu || tightDesktop) ? 12 : 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                      color: _headerText,
                    ),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(
            width: useMenu
                ? AppDimens.xs
                : tightDesktop
                ? 6
                : compactDesktop
                ? 10
                : 14,
          ),

          _NavActionButton(
            label: 'Sign Up',
            onPressed: () => context.go(AppRoutes.signup),
            textColor: _headerBlue,
            isOutlined: true,
            borderSide: const BorderSide(color: _headerBlue, width: 1.5),
            horizontalPadding: useMenu
                ? 12
                : tightDesktop
                ? 12
                : 18,
            fontSize: (useMenu || tightDesktop) ? 12 : 13,
          ),

          // 'Become Provider' is displayed on Desktop only; on Mobile/Tablet it is placed in the drawer (side_bar.dart)
          if (!useMenu) ...[
            SizedBox(
              width: tightDesktop
                  ? 8
                  : compactDesktop
                  ? 12
                  : 18,
            ),
            _NavActionButton(
              label: 'Become Provider',
              onPressed: () => context.go(AppRoutes.becomeProvider),
              textColor: Colors.white,
              color: _headerBlue,
              horizontalPadding: tightDesktop
                  ? 10
                  : compactDesktop
                  ? 14
                  : 18,
              fontSize: tightDesktop ? 12 : 13,
            ),
          ],
        ],
      ),
    );
  }
}

class _NavActionButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final Color? color;
  final Color textColor;
  final IconData? prefixIcon;
  final bool isOutlined;
  final BorderSide? borderSide;
  final double horizontalPadding;
  final double fontSize;

  const _NavActionButton({
    required this.label,
    required this.onPressed,
    required this.textColor,
    this.color,
    this.prefixIcon,
    this.isOutlined = false,
    this.borderSide,
    this.horizontalPadding = AppDimens.md,
    this.fontSize = AppDimens.fontMd,
  });

  @override
  State<_NavActionButton> createState() => _NavActionButtonState();
}

class _NavActionButtonState extends State<_NavActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isOutlined
        ? (_isHovered
              ? widget.textColor.withValues(alpha: 0.08)
              : Colors.white)
        : (_isHovered
              ? (widget.color ?? _headerBlue).withValues(alpha: 0.88)
              : widget.color ?? _headerBlue);

    return SelectionContainer.disabled(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 38,
            padding: EdgeInsets.symmetric(horizontal: widget.horizontalPadding),
            decoration: BoxDecoration(
              color: bgColor,
              border: widget.isOutlined
                  ? Border.fromBorderSide(
                      widget.borderSide ?? BorderSide(color: widget.textColor),
                    )
                  : null,
              borderRadius: BorderRadius.circular(8),
              boxShadow: (_isHovered && !widget.isOutlined)
                  ? const [
                      BoxShadow(
                        color: Color(0x330874F8),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.prefixIcon != null) ...[
                  Icon(
                    widget.prefixIcon,
                    size: 18,
                    color: widget.textColor,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  widget.label,
                  style: ReferralFonts.roboto(
                    color: widget.textColor,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                    fontSize: widget.fontSize,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final Color textColor;
  final VoidCallback onTap;
  final bool isActive;
  final double fontSize;
  final double horizontalPadding;

  const _NavLink({
    required this.label,
    required this.textColor,
    required this.onTap,
    this.isActive = false,
    this.fontSize = AppDimens.fontMd,
    this.horizontalPadding = 10.0,
  });

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final currentColor = widget.isActive
        ? _headerBlue
        : (_isHovered ? _headerBlue : widget.textColor);

    return SelectionContainer.disabled(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.horizontalPadding,
              vertical: 8,
            ),
            child: Text(
              widget.label,
              style: ReferralFonts.roboto(
                fontSize: widget.fontSize,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
                color: currentColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
