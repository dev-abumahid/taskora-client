import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/notification/model/get_notifications/notification_item.dart';
import 'package:service_marketplace_au_frontend/features/notification/viewmodel/notification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationPage extends ConsumerStatefulWidget {
  const NotificationPage({super.key});

  @override
  ConsumerState<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends ConsumerState<NotificationPage> {
  final ScrollController _scrollController = ScrollController();

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(paginatedNotificationsProvider.notifier).fetchNextPage();
    }
  }

  void _notificationRedirection(NotificationItem notification) {
    ref
        .read(notificationViewModelProvider.notifier)
        .markAsRead(notification.id);

    if (notification.type == "new_message") {
      final conversationId = notification.data!['conversationId'].toString();
      context.push(
        RouteNames.chatGeneralConversation.replaceFirst(
          ':conversationId',
          conversationId,
        ),
      );
    } else if (notification.type == "support_reply") {
      final ticketId = notification.data!['ticketId'].toString();
      context.push(
        RouteNames.chatSupportConversation.replaceFirst(':ticketId', ticketId),
      );
    } else if (notification.type == "warning_thread_message") {
      final threadId = notification.data!['threadId'].toString();
      context.push(
        RouteNames.chatWarningConversation.replaceFirst(':threadId', threadId),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paginatedAsync = ref.watch(paginatedNotificationsProvider);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (_, _) async {
        await ref.read(notificationViewModelProvider.notifier).markAllAsRead();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: const SecondaryAppBar(title: 'Notification'),
        body: SafeArea(
          child: paginatedAsync.when(
            data: (state) {
              final notifications = state.items;
              if (notifications.isEmpty) {
                return const Center(child: Text('No notifications'));
              }
              return RefreshIndicator(
                onRefresh: () async =>
                    ref.read(paginatedNotificationsProvider.notifier).refresh(),
                child: ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(AppDimens.md),
                  itemCount:
                      notifications.length + (state.hasReachedMax ? 0 : 1),
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppDimens.md),
                  itemBuilder: (context, index) {
                    if (index == notifications.length) {
                      return const PaginationLoading();
                    }

                    final notification = notifications[index];
                    return _NotificationItem(
                      notification: notification,
                      onTap: () => _notificationRedirection(notification),
                    );
                  },
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),
        ),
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
    final bool isRead = notification.readAt != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(AppDimens.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(
            color: isRead ? const Color(0xFFE8E8E8) : AppColors.primary,
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notification Icon inside a grey box
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE8E8E8),
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
              ),
              padding: const EdgeInsets.all(AppDimens.sm),
              child: ReusableSvgImage(
                assetPath: _getIconPath(notification.type),
                width: 24,
                height: 24,
              ),
            ),
            const SizedBox(width: AppDimens.md),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: AppDimens.fontLg,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimens.sm),
                      Text(
                        timeago.format(
                          DateTime.parse(notification.createdAt ?? ""),
                        ),
                        style: const TextStyle(
                          fontSize: AppDimens.fontSm,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.xs),
                  Text(
                    notification.body,
                    style: const TextStyle(
                      fontSize: AppDimens.fontMd,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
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
}
