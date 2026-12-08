import 'package:flutter/material.dart';

/// Exposes outer mobile shell controls (drawer & branch switching) to child
/// pages, app bars, and drawers inside [StatefulShellRoute.indexedStack].
class MobileShellScope extends InheritedWidget {
  final VoidCallback openDrawer;
  final VoidCallback closeDrawer;
  final void Function(int index, {bool initialLocation}) goBranch;

  const MobileShellScope({
    super.key,
    required this.openDrawer,
    required this.closeDrawer,
    required this.goBranch,
    required super.child,
  });

  static MobileShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MobileShellScope>();
  }

  @override
  bool updateShouldNotify(covariant MobileShellScope oldWidget) => false;
}
