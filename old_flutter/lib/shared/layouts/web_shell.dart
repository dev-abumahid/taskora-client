import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/constants/auth_messages.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/core/utils/riverpod_invalidation.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/view/web/report_page.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/admin_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/incomplete_web_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_shell_footer.dart';

/// Web shell — persistent left sidebar with nav items.
/// Used via ShellRoute. Child renders the main content area.
class WebShell extends ConsumerWidget {
  final NavBarRole role;
  final Widget child;
  const WebShell({super.key, required this.role, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    final seekerActionItems = [
      if (role != NavBarRole.admin)
        ActionItem(
          label: 'Report',
          icon: "assets/icons/report_icon.svg",
          textColor: AppColors.accent,
          iconColor: AppColors.accent,
          onTap: () {
            if (isMobileOrTablet) {
              context.pop(context);
            }
            showReportDialog(context, isFromSeekerSide: true);
          },
        ),
      ActionItem(
        label: 'Log Out',
        icon: "assets/icons/delete_icon.svg",
        iconColor: AppColors.error,
        onTap: () {
          if (isMobileOrTablet) {
            context.pop(context);
          }
          invalidateEverything(ref);
          final router = GoRouter.of(context);
          ref
              .read(pendingSnackbarProvider.notifier)
              .set(AuthMessages.logoutSuccess);
          router.go(RouteNames.login);
          ref.read(authViewmodelProvider.notifier).logout();
        },
      ),
    ];

    // Main structural sidebar instance configured with responsive flags
    final mainSidebar = Sidebar(
      currentLocation: location,
      items: (role == NavBarRole.seeker)
          ? [
              if (isMobileOrTablet)
                SidebarItem(
                  'Request a Service',
                  "assets/icons/ros_icon.svg",
                  RouteNames.postTask,
                ),
              ...AppConstants.seekerSidebarItems,
            ]
          : (role == NavBarRole.provider)
          ? AppConstants.providerSidebarItems
          : AppConstants.adminSidebarItems,
      actionItems: seekerActionItems,
      isMobileOrTablet: isMobileOrTablet,
      showBecomeProvider: false,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isMobileOrTablet
          ? Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(),
              width: screenWidth,
              child: mainSidebar,
            )
          : null,
      // 1. Wrap the entire viewport in a SingleChildScrollView
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 2. Wrap the core screen content in a box that forces it to take up exactly 100% of the screen height
            SizedBox(
              height: MediaQuery.of(context).size.height,
              child: Column(
                children: [
                  // ── AppBar / Nav Bar ──
                  Builder(
                    builder: (innerContext) {
                      return (role == NavBarRole.admin)
                          ? AdminNavBar(
                              onMenuPressed: () {
                                Scaffold.of(innerContext).openDrawer();
                              },
                            )
                          : LoggedInNavBar(
                              role: role,
                              onMenuPressed: () {
                                Scaffold.of(innerContext).openDrawer();
                              },
                            );
                    },
                  ),
                  // ── Left Sidebar & Child Page Content ──
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!isMobileOrTablet) ...[
                          Container(
                            color: AppColors.surface,
                            child: mainSidebar,
                          ),
                          const VerticalDivider(width: 1),
                        ],
                        // The child page safely fills the remaining screen space
                        Expanded(
                          child: Column(
                            children: [
                              IncompleteWebWidget(role: role),
                              // Expanded forces 'child' to fill the remaining vertical height safely
                              Expanded(child: child),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // 3. The footers now naturally sit right below the 100vh fold line
            if (isMobileOrTablet) WebFooter() else const WebShellFooter(),
          ],
        ),
      ),
    );
  }
}
