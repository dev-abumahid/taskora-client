import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/viewmodel/badge_provider.dart';
import 'package:service_marketplace_au_frontend/features/notification/model/get_notifications/notification_item.dart';
import 'package:service_marketplace_au_frontend/features/notification/viewmodel/notification_provider.dart';
import 'package:service_marketplace_au_frontend/features/notification/viewmodel/notification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';

/// Bell icon button that opens a notification dropdown on tap.
class NotificationButton extends ConsumerStatefulWidget {
  final Color color;
  final int? unreadCount;
  final NavBarRole role;

  const NotificationButton({
    super.key,
    required this.color,
    required this.role,
    this.unreadCount,
  });

  @override
  ConsumerState<NotificationButton> createState() => _NotificationButtonState();
}

class _NotificationButtonState extends ConsumerState<NotificationButton> {
  final _layerLink = LayerLink();
  OverlayEntry? _entry;
  bool _open = false;

  void _toggle() => _open ? _close() : _openDropdown();

  void _openDropdown() {
    ref.invalidate(notificationsProvider);
    _entry = OverlayEntry(
      builder: (_) => _NotificationOverlay(
        link: _layerLink,
        onClose: _close,
        role: widget.role,
      ),
    );
    Overlay.of(context).insert(_entry!);
    setState(() => _open = true);
  }

  void _close() {
    _entry?.remove();
    _entry = null;
    if (mounted) {
      setState(() => _open = false);
    }
  }

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: InkWell(
        onTap: _toggle,
        borderRadius: BorderRadius.circular(50),
        child: Container(
          padding: const EdgeInsets.all(
            6,
          ), // Adjusted padding to make space for the badge
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                size: 25,
                color: widget.color,
              ),
              if (widget.unreadCount != null && widget.unreadCount! > 0)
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
                      '${widget.unreadCount}',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Overlay wrapper ────────────────────────────────────────────────────────────

class _NotificationOverlay extends StatelessWidget {
  final LayerLink link;
  final VoidCallback onClose;
  final NavBarRole role;

  const _NotificationOverlay({
    required this.link,
    required this.onClose,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Full-screen transparent barrier to dismiss on outside tap
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            behavior: HitTestBehavior.translucent,
            child: const SizedBox.expand(),
          ),
        ),

        // Anchored dropdown — appears below-right of the bell icon
        CompositedTransformFollower(
          link: link,
          showWhenUnlinked: false,
          targetAnchor: Alignment.bottomRight,
          followerAnchor: Alignment.topRight,
          offset: const Offset(0, 4),
          child: Material(
            color: Colors.transparent,
            child: Consumer(
              builder: (ctx, ref, _) => _NotificationCard(
                onClose: onClose, // Pass onClose callback down
                onTap: () {
                  if (role == NavBarRole.seeker) {
                    context.go(RouteNames.notifications);
                  } else if (role == NavBarRole.provider) {
                    context.go(RouteNames.providerNotifications);
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Card ───────────────────────────────────────────────────────────────────────

class _NotificationCard extends ConsumerWidget {
  final VoidCallback onTap;
  final VoidCallback onClose; // Added onClose

  const _NotificationCard({required this.onTap, required this.onClose});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(paginatedNotificationsProvider);

    return Container(
      width: 340,
      constraints: const BoxConstraints(maxHeight: 420),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
            child: Row(
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    ref
                        .read(notificationViewModelProvider.notifier)
                        .markAllAsRead();

                    ref.read(badgeProvider.notifier).setNotificationCount(0);
                  },
                  icon: const Icon(
                    Icons.done_all_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.divider),

          // ── Notification list ────────────────────────────────────────────
          Flexible(
            child: notificationsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'Failed to load notifications',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
              data: (paginatedState) {
                if (paginatedState.items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No notifications yet',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  );
                }

                return CustomPaginatedListView<NotificationItem>(
                  items: paginatedState.items,
                  hasMore: !paginatedState.hasReachedMax,
                  isLoadingMore: paginatedState.isLoadingMore,
                  onLoadMore: () async {
                    await ref
                        .read(paginatedNotificationsProvider.notifier)
                        .fetchNextPage();
                  },
                  itemBuilder: (context, item) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _NotificationTile(item: item),
                        const Divider(height: 1, color: AppColors.divider),
                      ],
                    );
                  },
                );
              },
            ),
          ),

          const Divider(height: 1, color: AppColors.divider),

          // ── Footer button ────────────────────────────────────────────────
          InkWell(
            onTap: () {
              onClose(); // Properly closes overlay
              onTap(); // Properly executes navigation callback
            },
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: const Center(
                child: Text(
                  'View All Notifications',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// ── Tile ───────────────────────────────────────────────────────────────────────

class _NotificationTile extends ConsumerWidget {
  final NotificationItem item;

  const _NotificationTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () {
        ref.read(notificationViewModelProvider.notifier).markAsRead(item.id);
      },
      child: Container(
        color: item.readAt != null
            ? null
            : AppColors.primaryLight.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.divider,
              child: const Icon(
                Icons.person_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),

            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (item.body.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    _timeAgo(item.createdAt ?? ''),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),

            // Unread indicator dot
            if (item.readAt == null)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 8),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(String? createdAt) {
    if (createdAt == null || createdAt.isEmpty) return '';
    final date = DateTime.tryParse(createdAt);
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inDays >= 1) {
      return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    }
    if (diff.inHours >= 1) {
      return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
    }
    if (diff.inMinutes >= 1) return '${diff.inMinutes} min ago';
    return 'Just now';
  }
}
