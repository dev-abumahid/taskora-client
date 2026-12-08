import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/riverpod_invalidation.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/layouts/mobile_shell_scope.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/side_drawers/side_drawer_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/side_drawers/side_drawer_item.dart';

import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class ProviderSideDrawer extends ConsumerStatefulWidget {
  const ProviderSideDrawer({super.key});

  @override
  ConsumerState<ProviderSideDrawer> createState() => _ProviderSideDrawerState();
}

class _ProviderSideDrawerState extends ConsumerState<ProviderSideDrawer> {
  bool _isReferralExpanded = false;

  void _closeDrawer(BuildContext context) {
    final shellScope = MobileShellScope.maybeOf(context);
    if (shellScope != null) {
      shellScope.closeDrawer();
    } else {
      Scaffold.maybeOf(context)?.closeDrawer();
    }
  }

  void _goHomeBranch(BuildContext context) {
    _closeDrawer(context);
    final shellScope = MobileShellScope.maybeOf(context);
    if (shellScope != null) {
      shellScope.goBranch(0, initialLocation: true);
    } else {
      context.go(RouteNames.providerHome);
    }
  }

  void _pushRootRoute(BuildContext context, String route) {
    _closeDrawer(context);
    context.push(route);
  }

  @override
  Widget build(BuildContext context) {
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
              onTap: () => _goHomeBranch(context),
            ),
            // SideDrawerItem(
            //   icon: 'assets/icons/notification_icon.svg',
            //   label: 'Notifications',
            //   onTap: () => _pushRootRoute(context, RouteNames.providerNotifications),
            // ),
            SideDrawerItem(
              icon: 'assets/icons/payment_icon.svg',
              label: 'Payments',
              onTap: () => _pushRootRoute(context, RouteNames.providerPayment),
            ),
            // [Added on 29 Oct 2026 - Provider Rewards & Bonuses (Expandable)]
            _buildExpandableReferralTile(context),
            SideDrawerItem(
              icon: 'assets/icons/refund_request_icon.svg',
              label: 'Refund Requests',
              onTap: () =>
                  _pushRootRoute(context, RouteNames.providerRefundRequest),
            ),
            SideDrawerItem(
              icon: 'assets/icons/booking_icon.svg',
              label: 'Bookings',
              onTap: () => _pushRootRoute(context, RouteNames.providerBookings),
            ),
            SideDrawerItem(
              icon: 'assets/icons/setting_icon.svg',
              label: 'Account Settings',
              onTap: () => _pushRootRoute(context, RouteNames.providerSettings),
            ),
            SideDrawerItem(
              icon: 'assets/icons/help_support_icon.svg',
              label: 'Help & Support',
              onTap: () => _pushRootRoute(context, RouteNames.helpAndSupport),
            ),
            SideDrawerItem(
              icon: 'assets/icons/verification_icon.svg',
              label: 'Safety',
              onTap: () => _pushRootRoute(context, RouteNames.safety),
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

  Widget _buildExpandableReferralTile(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const ReusableSvgImage(
            assetPath: 'assets/icons/referral.svg',
            color: AppColors.primary,
            width: 20,
            height: 20,
          ),
          title: const Text(
            'Referral Program',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppDimens.fontMd,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: Icon(
            _isReferralExpanded
                ? Icons.keyboard_arrow_up
                : Icons.keyboard_arrow_down,
            color: AppColors.textSecondary,
          ),
          onTap: () {
            setState(() {
              _isReferralExpanded = !_isReferralExpanded;
            });
          },
          contentPadding: const EdgeInsets.symmetric(horizontal: AppDimens.lg),
          horizontalTitleGap: AppDimens.md,
        ),
        if (_isReferralExpanded) ...[
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: SideDrawerItem(
              icon: 'assets/icons/reward.svg',
              label: 'Rewards & Referrals',
              onTap: () => _pushRootRoute(context, RouteNames.providerWallet),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: SideDrawerItem(
              icon: 'assets/icons/payment_icon.svg',
              label: 'Wallet',
              onTap: () =>
                  _pushRootRoute(context, RouteNames.providerWithdrawalWallet),
            ),
          ),
        ],
      ],
    );
  }
}
