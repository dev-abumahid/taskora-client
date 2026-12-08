import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

/// Full-screen background for all auth pages.
/// Uses AppColors.heroOverlay for the darkening tint — no inline Color literals.
class AuthBackground extends StatelessWidget {
  final Widget child;
  final VoidCallback? onBack;

  const AuthBackground({super.key, required this.child, this.onBack});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    // Only inline the logo on mobile/tablet widths or if an on-screen keyboard
    // opens on a narrower screen; desktop/laptop views keep the top-left logo.
    final useInlineLogo =
        isMobileOrTablet || (isKeyboardOpen && size.width <= 1024);
    final logoTap = onBack ?? () => context.go(RouteNames.landing);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image — electrician / switchboard
          Image.network(
            'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=1600&q=80',
            fit: BoxFit.cover,
            color: AppColors.heroOverlay,
            colorBlendMode: BlendMode.darken,
            errorBuilder: (_, _, _) =>
                ColoredBox(color: AppColors.heroBackgroundFilter),
          ),

          // Centred, scrollable card. Keeping child at a fixed Column slot
          // prevents Form/TextField deactivation when layout toggles.
          Center(
            child: SafeArea(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  AppDimens.md,
                  useInlineLogo ? AppDimens.md : AppDimens.xl2,
                  AppDimens.md,
                  AppDimens.xl2,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppDimens.contentMaxWidth + 60,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      useInlineLogo
                          ? Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppDimens.md,
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: _LogoHomeButton(
                                  onTap: logoTap,
                                  isInline: true,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Logo — fixed top-left on desktop/laptop screens
          if (!useInlineLogo)
            Positioned(
              top: AppDimens.md,
              left: AppDimens.sm,
              child: SafeArea(
                child: _LogoHomeButton(onTap: logoTap),
              ),
            ),
        ],
      ),
    );
  }
}

class _LogoHomeButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isInline;

  const _LogoHomeButton({required this.onTap, this.isInline = false});

  @override
  Widget build(BuildContext context) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.only(
            left: (isInline || isMobileOrTablet) ? 0 : 100,
          ),
          child: Image.asset(
            AppConstants.companyLogoPath,
            fit: BoxFit.contain,
            height: isInline ? 40 : 45,
          ),
        ),
      ),
    );
  }
}
