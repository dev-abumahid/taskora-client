import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/viewmodel/badge_provider.dart';
import 'package:service_marketplace_au_frontend/shared/providers/nav_profile_provider.dart';
import 'package:service_marketplace_au_frontend/core/utils/initials_utils.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/company_logo.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';

/// App bar shown to logged-in admin users.
class AdminNavBar extends ConsumerWidget {
  final VoidCallback? onMenuPressed;

  const AdminNavBar({super.key, this.onMenuPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navProfile = ref.watch(navProfileProvider);
    final badgeState = ref.watch(badgeProvider);
    final isMobile = LayoutUtils.isMobile(context);
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    final currentPageIsBidNotification =
        GoRouterState.of(context).uri.path == (RouteNames.adminBidNotification);
    final currentPageIsNotification =
        GoRouterState.of(context).uri.path == RouteNames.adminNotification;

    return Container(
      height: AppDimens.webNavHeight,
      padding: EdgeInsets.symmetric(
        horizontal: isMobileOrTablet ? AppDimens.sm : AppDimens.pageHPadding,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.divider, width: 1)),
      ),
      child: Center(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isMobileOrTablet)
              IconButton(
                icon: const Icon(
                  Icons.menu_rounded,
                  color: AppColors.textPrimary,
                ),
                onPressed: () {
                  if (onMenuPressed != null) {
                    onMenuPressed!();
                  } else {
                    Scaffold.of(context).openDrawer();
                  }
                },
              ),
            // Logo — taps to the home route for the admin role
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () => context.go(RouteNames.adminDashboard),
                  child: CompanyLogo(
                    isTransparent: false,
                    isTextBlack: true,
                    iconSize: isMobile ? 28 : 48,
                  ),
                ),
              ),
            ),

            // Gavel icon (Bid Notifications)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobileOrTablet ? 0 : AppDimens.md,
              ),
              decoration: BoxDecoration(
                color: currentPageIsBidNotification
                    ? AppColors.primary
                    : Colors.transparent,
              ),
              child: IconButton(
                icon: Icon(
                  Icons.gavel_rounded,
                  color: currentPageIsBidNotification
                      ? Colors.white
                      : AppColors.textPrimary,
                ),
                onPressed: () => context.go(RouteNames.adminBidNotification),
              ),
            ),
            const SizedBox(width: AppDimens.sm),

            // Notification bell
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobileOrTablet ? 0 : AppDimens.md,
              ),
              decoration: BoxDecoration(
                color: currentPageIsNotification
                    ? AppColors.primary
                    : Colors.transparent,
              ),
              child: IconButton(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      color: currentPageIsNotification
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                    if (badgeState.notificationCount > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '${badgeState.notificationCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                onPressed: () => context.go(RouteNames.adminNotification),
              ),
            ),
            const SizedBox(width: AppDimens.md),

            // Profile Section
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobileOrTablet ? 0 : AppDimens.pageHPadding,
              ),
              child: _AdminNavProfile(profile: navProfile.value),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminNavProfile extends StatelessWidget {
  final NavProfile? profile;

  const _AdminNavProfile({required this.profile});

  @override
  Widget build(BuildContext context) {
    final email =
        profile?.email ??
        sb.Supabase.instance.client.auth.currentUser?.email ??
        'admin@servicehub.com';

    final String firstName = profile?.firstName ?? 'Admin';
    final String lastName = profile?.lastName ?? 'User';
    final fullName = '$firstName $lastName'.trim();

    final isMobile = LayoutUtils.isMobile(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AdminNavAvatar(profile: profile),
        if (!isMobile) ...[
          const SizedBox(width: AppDimens.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 190),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppDimens.fontSm,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AdminNavAvatar extends StatelessWidget {
  final NavProfile? profile;

  const _AdminNavAvatar({required this.profile});

  @override
  Widget build(BuildContext context) {
    if (profile == null) {
      return const CircleAvatar(
        radius: 20,
        backgroundColor: AppColors.primaryLight,
        child: Icon(Icons.person_rounded, size: 22, color: AppColors.primary),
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
      width: 40,
      height: 40,
      imageCircular: true,
    );
  }
}
