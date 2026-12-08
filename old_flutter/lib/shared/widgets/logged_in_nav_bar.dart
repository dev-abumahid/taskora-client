import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/viewmodel/badge_provider.dart';
import 'package:service_marketplace_au_frontend/shared/providers/nav_profile_provider.dart';
import 'package:service_marketplace_au_frontend/core/utils/initials_utils.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/chat_dropdown.dart';
import 'package:service_marketplace_au_frontend/features/notification/view/web/notification_dropdown.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/support_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/company_logo.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';

enum NavBarRole { landing, seeker, provider, admin }

/// App bar shown to logged-in users.
/// Pass [role] to control which navigation items are visible.
///
/// | Role     | Nav items shown                                          |
/// |----------|----------------------------------------------------------|
/// | landing  | Browse Services · Browse Providers                       |
/// | seeker   | Browse Providers · Requested Services + Request button   |
/// | provider | Browse Providers                                         |
/// | admin    | Manage Users · Manage Jobs                               |

class LoggedInNavBar extends ConsumerWidget {
  final bool isTransparent;
  final NavBarRole role;
  final VoidCallback? onMenuPressed;

  const LoggedInNavBar({
    super.key,
    this.isTransparent = false,
    this.role = NavBarRole.seeker,
    this.onMenuPressed,
  });

  static const double tabletBreakpoint = 768.0;

  String get _logoDestination => switch (role) {
    NavBarRole.landing => RouteNames.landing,
    NavBarRole.seeker => RouteNames.seekerHome,
    NavBarRole.provider => RouteNames.providerHome,
    NavBarRole.admin => RouteNames.adminDashboard,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobileOrTablet =
        onMenuPressed != null && LayoutUtils.isMobileOrTablet(context);
    final isCompactMobile = isMobileOrTablet && screenWidth < 400;

    final iconColor = isTransparent ? Colors.white : AppColors.textPrimary;
    final badgeState = ref.watch(badgeProvider);
    final navProfile = ref.watch(navProfileProvider);

    return Container(
      height: AppDimens.webNavHeight,
      padding: EdgeInsets.symmetric(
        horizontal: isCompactMobile
            ? AppDimens.sm
            : (isMobileOrTablet ? AppDimens.md : AppDimens.pageHPadding),
      ),
      decoration: BoxDecoration(
        color: isTransparent ? Colors.transparent : Colors.white,
        border: isTransparent
            ? null
            : Border(bottom: BorderSide(color: AppColors.divider, width: 1)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Row(
            children: [
              // Show Hamburger Trigger fallback option if layout size hits mobile constraints
              if (isMobileOrTablet) ...[
                IconButton(
                  onPressed:
                      onMenuPressed ??
                      () {
                        // Safety execution block if callback parameter wasn't bound directly
                        Scaffold.of(context).openDrawer();
                      },
                  constraints: isCompactMobile
                      ? const BoxConstraints(minWidth: 36, minHeight: 36)
                      : null,
                  padding: isCompactMobile ? EdgeInsets.zero : null,
                  icon: Icon(Icons.menu, color: iconColor),
                ),
                SizedBox(width: isCompactMobile ? 2 : AppDimens.xs),
              ],

              if (isMobileOrTablet)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => context.go(_logoDestination),
                        child: CompanyLogo(
                          isTransparent: isTransparent,
                          isTextBlack: !isTransparent,
                          iconSize: isCompactMobile ? 28 : 35,
                        ),
                      ),
                    ),
                  ),
                )
              else
                GestureDetector(
                  onTap: () => context.go(_logoDestination),
                  child: CompanyLogo(
                    isTransparent: isTransparent,
                    isTextBlack: !isTransparent,
                    iconSize: 48,
                  ),
                ),

              // Inline Action Routes (Desktop only)
              if (!isMobileOrTablet) ...[
                const SizedBox(width: AppDimens.xl4),
                if (role == NavBarRole.landing) ...[
                  _NavLink(
                    label: 'Browse Services',
                    isTransparent: isTransparent,
                    route: RouteNames.browseServices,
                    onTap: () => context.push(RouteNames.browseServices),
                  ),
                  const SizedBox(width: AppDimens.xl),
                  _NavLink(
                    label: 'Browse Providers',
                    isTransparent: isTransparent,
                    route: RouteNames.browseProviders,
                    onTap: () => context.push(RouteNames.browseProviders),
                  ),
                ],
                if (role == NavBarRole.seeker) ...[
                  _NavLink(
                    label: 'Browse Providers',
                    isTransparent: isTransparent,
                    route: RouteNames.browseProviders,
                    onTap: () => context.push(RouteNames.browseProviders),
                  ),
                  const SizedBox(width: AppDimens.xl),
                  _NavLink(
                    label: 'Requested Services',
                    isTransparent: isTransparent,
                    route: RouteNames.seekerServices,
                    onTap: () => context.go(RouteNames.seekerServices),
                  ),
                ],
                if (role == NavBarRole.provider) ...[
                  _NavLink(
                    label: 'Browse Services',
                    isTransparent: isTransparent,
                    route: RouteNames.providerFeed,
                    onTap: () => context.push(RouteNames.providerFeed),
                  ),
                ],
                if (role == NavBarRole.admin) ...[
                  _NavLink(
                    label: 'Manage Users',
                    isTransparent: isTransparent,
                    route: RouteNames.adminUsers,
                    onTap: () => context.go(RouteNames.adminUsers),
                  ),
                  const SizedBox(width: AppDimens.xl),
                  _NavLink(
                    label: 'Manage Jobs',
                    isTransparent: isTransparent,
                    route: RouteNames.adminTasks,
                    onTap: () => context.go(RouteNames.adminTasks),
                  ),
                ],
              ],

              if (!isMobileOrTablet) const Spacer(),

              if (role == NavBarRole.seeker || role == NavBarRole.provider) ...[
                NotificationButton(
                  color: iconColor,
                  unreadCount: badgeState.notificationCount,
                  role: role,
                ),
                SizedBox(width: isCompactMobile ? 2 : AppDimens.sm),

                if (!isMobileOrTablet) ...[
                  ChatButton(
                    color: iconColor,
                    unreadCount: badgeState.messageCount,
                    role: role,
                  ),
                  const SizedBox(width: AppDimens.sm),
                ],
              ],

              SupportButton(color: iconColor),
              SizedBox(width: isCompactMobile ? AppDimens.xs : AppDimens.md),

              GestureDetector(
                onTap: () {
                  if (role == NavBarRole.provider) {
                    context.go(RouteNames.providerSettings);
                  } else {
                    context.go(RouteNames.settings);
                  }
                },
                child: _NavAvatar(
                  profile: navProfile.value,
                  isTransparent: isTransparent,
                ),
              ),

              if (!isMobileOrTablet && role == NavBarRole.seeker) ...[
                const SizedBox(width: AppDimens.md),
                PrimaryButton(
                  label: 'Request for Service',
                  width: null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.md,
                    vertical: AppDimens.smMd,
                  ),
                  onPressed: () => context.push(RouteNames.postTask),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Private _NavLink and _NavAvatar utilities remain the same below...
class _NavLink extends StatelessWidget {
  final String label;
  final bool isTransparent;
  final VoidCallback onTap;
  final String? route;

  const _NavLink({
    required this.label,
    required this.onTap,
    this.isTransparent = false,
    this.route,
  });

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;
    final isActive = route != null && currentPath == route;
    final activeColor = isTransparent ? Colors.white : AppColors.primary;
    final defaultColor = isTransparent ? Colors.white : AppColors.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.sm,
          vertical: AppDimens.xs,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppDimens.fontMd,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? activeColor : defaultColor,
          ),
        ),
      ),
    );
  }
}

class _NavAvatar extends StatelessWidget {
  final NavProfile? profile;
  final bool isTransparent;

  const _NavAvatar({required this.profile, required this.isTransparent});

  @override
  Widget build(BuildContext context) {
    if (profile == null) {
      return CircleAvatar(
        radius: 18,
        backgroundColor: isTransparent
            ? Colors.white24
            : AppColors.primaryLight,
        child: Icon(
          Icons.person_rounded,
          size: 20,
          color: isTransparent ? Colors.white : AppColors.primary,
        ),
      );
    }

    final initials = getInitials(
      firstName: profile!.firstName,
      lastName: profile!.lastName,
    );

    return ProfilePic(
      imageUrl: profile!.avatarUrl ?? '',
      placeholder: profile!.firstName ?? '',
      initials: initials,
      width: 36,
      height: 36,
      imageCircular: true,
    );
  }
}
