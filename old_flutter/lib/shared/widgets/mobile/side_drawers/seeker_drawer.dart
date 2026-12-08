import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/core/utils/riverpod_invalidation.dart';
import 'package:service_marketplace_au_frontend/shared/layouts/mobile_shell_scope.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../features/auth/viewmodel/auth_viewmodel.dart';
import '../../../../routing/route_names.dart';
import 'side_drawer_header.dart';
import 'side_drawer_item.dart';

class SeekerDrawer extends ConsumerWidget {
  const SeekerDrawer({super.key});

  void _closeDrawer(BuildContext context) {
    final shellScope = MobileShellScope.maybeOf(context);
    if (shellScope != null) {
      shellScope.closeDrawer();
    } else {
      Scaffold.maybeOf(context)?.closeDrawer();
    }
  }

  void _switchBranch(
    BuildContext context,
    int index,
    String fallbackRoute,
  ) {
    _closeDrawer(context);
    final shellScope = MobileShellScope.maybeOf(context);
    if (shellScope != null) {
      shellScope.goBranch(index, initialLocation: true);
    } else {
      context.go(fallbackRoute);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
          children: [
            SideDrawerHeader(),

            const Divider(height: 2, color: AppColors.divider),

            SideDrawerItem(
              icon: 'assets/icons/home_icon.svg',
              label: 'Home',
              onTap: () => _switchBranch(context, 0, RouteNames.seekerHome),
            ),
            SideDrawerItem(
              icon: 'assets/icons/bidding_icon.svg',
              label: 'Active Bidding',
              onTap: () {
                _closeDrawer(context);
                context.go('${RouteNames.seekerHome}/active-bidding');
              },
            ),
            SideDrawerItem(
              icon: 'assets/icons/booking_icon.svg',
              label: 'My Bookings',
              onTap: () {
                _closeDrawer(context);
                context.push(RouteNames.seekerBookings);
              },
            ),
            SideDrawerItem(
              icon: 'assets/icons/messages_icon.svg',
              label: 'Messages',
              onTap: () => _switchBranch(context, 2, RouteNames.seekerChat),
            ),
            SideDrawerItem(
              icon: 'assets/icons/payment_icon.svg',
              label: 'Payments',
              onTap: () {
                _closeDrawer(context);
                context.push(RouteNames.seekerPayment);
              },
            ),
            // [Added on 29 Oct 2026 - Seeker Rewards & Wallet]
            SideDrawerItem(
              icon: 'assets/icons/reward.svg',
              label: 'Referral & Rewards',
              onTap: () {
                _closeDrawer(context);
                context.push(RouteNames.seekerWallet);
              },
            ),
            SideDrawerItem(
              icon: 'assets/icons/favourite_icon.svg',
              label: 'Favourites',
              onTap: () {
                _closeDrawer(context);
                context.push(RouteNames.providerFavouritesProfile);
              },
            ),
            SideDrawerItem(
              icon: 'assets/icons/setting_icon.svg',
              label: 'Account Settings',
              onTap: () => _switchBranch(context, 3, RouteNames.settings),
            ),
            SideDrawerItem(
              icon: 'assets/icons/help_support_icon.svg',
              label: 'Help & Support',
              onTap: () {
                _closeDrawer(context);
                context.push(RouteNames.helpAndSupport);
              },
            ),
            SideDrawerItem(
              icon: 'assets/icons/verification_icon.svg',
              label: 'Safety',
              onTap: () {
                _closeDrawer(context);
                context.push(RouteNames.safety);
              },
            ),
            SideDrawerItem(
              icon: 'assets/icons/delete_icon.svg',
              label: 'Log Out',
              iconColor: AppColors.error,
              textColor: AppColors.error,
              onTap: () {
                _closeDrawer(context);
                invalidateEverything(ref);
                ref.read(authViewmodelProvider.notifier).logout();
                context.go(RouteNames.login);
              },
            ),
          ],
        ),
      ),
    );
  }
}
