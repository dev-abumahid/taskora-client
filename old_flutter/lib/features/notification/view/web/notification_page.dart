import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/notification/model/get_notifications/notification_item.dart';
import 'package:service_marketplace_au_frontend/features/notification/viewmodel/notification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class NotificationPage extends ConsumerStatefulWidget {
  const NotificationPage({super.key});

  @override
  ConsumerState<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends ConsumerState<NotificationPage> {
  @override
  void initState() {
    super.initState();

    // Refresh notifications every time the screen is opened
    Future.microtask(() {
      ref.read(notificationViewModelProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(paginatedNotificationsProvider);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C2D33),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () async {
                  await ref
                      .read(notificationViewModelProvider.notifier)
                      .markAllAsRead();
                },
                icon: ReusableSvgImage(
                  assetPath: "assets/icons/read_all_icon.svg",
                  width: 32,
                  height: 32,
                  color: Color(0xFF717272),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: notificationsAsync.when(
              data: (paginationState) {
                final notifications = paginationState.items;
                if (notifications.isEmpty) {
                  return const Center(child: Text('No notifications'));
                }
                return CustomPaginatedListView<NotificationItem>(
                  items: notifications,
                  hasMore: !paginationState.hasReachedMax,
                  isLoadingMore: paginationState.isLoadingMore,
                  onLoadMore: () => ref
                      .read(paginatedNotificationsProvider.notifier)
                      .fetchNextPage(),
                  itemBuilder: (context, notification) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _NotificationItem(
                        notification: notification,
                        onTap: () async {
                          await ref
                              .read(notificationViewModelProvider.notifier)
                              .markAsRead(notification.id);

                          if (notification.data != null &&
                              notification.data!['conversationId'] != null) {
                            final conversationId = notification
                                .data!['conversationId']
                                .toString();
                            final location = GoRouterState.of(context).uri.path;
                            final isProvider = location.startsWith('/provider');

                            final route = isProvider
                                ? RouteNames.providerChatRoom.replaceFirst(
                                    ':roomId',
                                    conversationId,
                                  )
                                : RouteNames.chatRoom.replaceFirst(
                                    ':roomId',
                                    conversationId,
                                  );
                            if (context.mounted) context.go(route);
                          }
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final NotificationItem notification;
  final VoidCallback onTap;

  const _NotificationItem({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: (notification.readAt != null)
                ? Color(0xFFE8E8E8)
                : AppColors.primary,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Notification Icon
            ReusableSvgImage(
              assetPath: _getIconPath(notification.type),
              width: 44,
              height: 44,
            ),

            const SizedBox(width: 18),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 18,
                      color: const Color(0xFF0E0E0E),
                    ),
                  ),
                  Text(
                    notification.body,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF717272),
                      fontWeight: FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _timeAgo(notification.createdAt),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6D6D6D),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getIconPath(String? type) {
    final t = type?.toLowerCase() ?? '';
    if (t.contains('chat') || t.contains('message')) {
      return 'assets/icons/notification/chat_notification_icon.svg';
    }
    switch (t) {
      case 'payment':
        return 'assets/icons/notification/payment_notification_icon.svg';
      case 'task':
      default:
        return 'assets/icons/notification/task_notification_icon.svg';
    }
  }

  String _timeAgo(String? createdAt) {
    if (createdAt == null) return '';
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
