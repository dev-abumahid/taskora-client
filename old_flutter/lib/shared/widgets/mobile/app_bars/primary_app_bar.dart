import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/viewmodel/badge_provider.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/layouts/mobile_shell_scope.dart';

class PrimaryAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const PrimaryAppBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use the shared badge provider so the mobile app bar stays in sync with
    // both the initial REST unread-count load (BadgeViewModel.loadBadges,
    // called on login/session restore) and the real-time `notification.badge`
    // socket event handled by SocketBridge. Counting unread items in the
    // first page of paginatedNotificationsProvider was wrong past page 1 and
    // ignored real-time updates entirely.
    final unreadCount = ref.watch(
      badgeProvider.select((s) => s.notificationCount),
    );

    // Determine user role from Auth Provider as requested
    final authState = ref.watch(authViewmodelProvider).value;
    final userRole = authState?.authResponse?.user.role;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.sm),
        child: Row(
          children: [
            Builder(
              builder: (context) {
                return IconButton(
                  onPressed: () {
                    final shellScope = MobileShellScope.maybeOf(context);
                    if (shellScope != null) {
                      shellScope.openDrawer();
                    } else {
                      Scaffold.maybeOf(context)?.openDrawer();
                    }
                  },
                  icon: const Icon(Icons.menu_rounded, size: 30),
                );
              },
            ),
            const SizedBox(width: AppDimens.sm),
            Image.asset("assets/logos/taskora_logo.png", height: 35),
            const Spacer(),
            IconButton(
              onPressed: () {
                final isProvider = userRole == AppConstants.roleProvider;
                context.push(
                  isProvider
                      ? RouteNames.providerNotifications
                      : RouteNames.notifications,
                );
              },
              icon: Badge(
                isLabelVisible: unreadCount > 0,
                label: Text(
                  unreadCount.toString(),
                  style: const TextStyle(fontSize: 10, color: Colors.white),
                ),
                alignment: Alignment.topRight,
                child: SvgPicture.asset(
                  "assets/icons/mobile/notification_icon.svg",
                  width: 24,
                  height: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}
