import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/layouts/mobile_shell_scope.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/mobile_bottom_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/side_drawers/provider_side_drawer.dart';

/// Persistent bottom navigation shell for the Provider mobile experience.
///
/// Wraps a [StatefulNavigationShell] so each tab preserves its own nested
/// navigation stack and scroll state while keeping the outer drawer above the
/// bottom navigation bar.
class ProviderMobileShell extends StatefulWidget {
  /// The stateful navigation shell managing all provider tab branches.
  final StatefulNavigationShell navigationShell;

  /// Creates a [ProviderMobileShell].
  const ProviderMobileShell({super.key, required this.navigationShell});

  @override
  State<ProviderMobileShell> createState() => _ProviderMobileShellState();
}

class _ProviderMobileShellState extends State<ProviderMobileShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _destinations = [
    MobileNavDestination(
      iconPath: 'assets/icons/mobile/home_icon.svg',
      label: 'Home',
    ),
    MobileNavDestination(
      iconPath: 'assets/icons/mobile/my_bids_icon.svg',
      label: 'My Bids',
    ),
    MobileNavDestination(
      iconPath: 'assets/icons/mobile/service_icon.svg',
      label: 'Services',
    ),
    MobileNavDestination(
      iconPath: 'assets/icons/mobile/message_icon.svg',
      label: 'Messages',
    ),
  ];

  static const _branchRoots = <String>{
    RouteNames.providerHome,
    RouteNames.providerBids,
    RouteNames.providerMyServices,
    RouteNames.providerChat,
  };

  static const _drawerRoots = <String>{
    RouteNames.providerHome,
    RouteNames.providerBids,
    RouteNames.providerMyServices,
  };

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _closeDrawer() {
    _scaffoldKey.currentState?.closeDrawer();
  }

  void _goBranch(int index, {bool initialLocation = false}) {
    widget.navigationShell.goBranch(index, initialLocation: initialLocation);
  }

  void _onTap(int index) {
    _goBranch(index, initialLocation: index == widget.navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;
    final path = GoRouterState.of(context).uri.path;
    final isAtBranchRoot = _branchRoots.contains(path);
    final allowDrawerDrag = _drawerRoots.contains(path);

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
          drawer: const ProviderSideDrawer(),
          drawerEnableOpenDragGesture: allowDrawerDrag,
          body: widget.navigationShell,
          bottomNavigationBar: MobileBottomNavBar(
            currentIndex: currentIndex,
            onDestinationSelected: _onTap,
            destinations: _destinations,
          ),
        ),
      ),
    );
  }
}
