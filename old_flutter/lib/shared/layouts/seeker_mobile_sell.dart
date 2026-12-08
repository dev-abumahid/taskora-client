import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/viewmodel/profile_completeness_view_model.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/layouts/mobile_shell_scope.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/mobile_bottom_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/side_drawers/seeker_drawer.dart';

/// Persistent bottom navigation shell for the Seeker mobile experience.
///
/// Wraps a [StatefulNavigationShell] so each tab preserves its own nested
/// navigation stack and scroll position while keeping the drawer full-height.
class SeekerMobileShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const SeekerMobileShell({super.key, required this.navigationShell});

  @override
  ConsumerState<SeekerMobileShell> createState() => _SeekerMobileShellState();
}

class _SeekerMobileShellState extends ConsumerState<SeekerMobileShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _destinations = [
    MobileNavDestination(
      iconPath: 'assets/icons/mobile/home_icon.svg',
      label: 'Home',
    ),
    MobileNavDestination(
      iconPath: 'assets/icons/mobile/service_icon.svg',
      label: 'Services',
    ),
    MobileNavDestination(
      iconPath: 'assets/icons/mobile/message_icon.svg',
      label: 'Messages',
    ),
    MobileNavDestination(
      iconPath: 'assets/icons/mobile/settings_icon.svg',
      label: 'Settings',
    ),
  ];

  static const _branchRoots = <String>{
    RouteNames.seekerHome,
    RouteNames.seekerServices,
    RouteNames.seekerChat,
    RouteNames.settings,
  };

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _closeDrawer() {
    _scaffoldKey.currentState?.closeDrawer();
  }

  void _goBranch(int index, {bool initialLocation = false}) {
    final previousIndex = widget.navigationShell.currentIndex;
    widget.navigationShell.goBranch(index, initialLocation: initialLocation);

    // Refresh home completeness banner when returning from Settings tab.
    if (previousIndex == 3 && index == 0) {
      ref.read(profileCompletenessProvider.notifier).fetchProfileCompleteness();
    }
  }

  void _onTap(int index) {
    _goBranch(index, initialLocation: index == widget.navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;
    final path = GoRouterState.of(context).uri.path;
    final isAtBranchRoot = _branchRoots.contains(path);
    final isHomeRoot = currentIndex == 0 && path == RouteNames.seekerHome;

    return MobileShellScope(
      openDrawer: _openDrawer,
      closeDrawer: _closeDrawer,
      goBranch: _goBranch,
      child: PopScope(
        canPop: currentIndex == 0 || !isAtBranchRoot,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && currentIndex != 0 && isAtBranchRoot) {
            _goBranch(0);
          }
        },
        child: Scaffold(
          key: _scaffoldKey,
          drawer: const SeekerDrawer(),
          drawerEnableOpenDragGesture: isHomeRoot,
          body: widget.navigationShell,
          bottomNavigationBar: MobileBottomNavBar(
            currentIndex: currentIndex,
            onDestinationSelected: _onTap,
            destinations: _destinations,
          ),
          floatingActionButton: isHomeRoot
              ? FloatingActionButton(
                  onPressed: () => context.push(RouteNames.postTask),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textWhite,
                  child: const Icon(Icons.add),
                )
              : null,
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
        ),
      ),
    );
  }
}
