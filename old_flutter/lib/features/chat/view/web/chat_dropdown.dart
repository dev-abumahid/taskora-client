import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_conversation/get_conversation_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/conversation_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';

/// Chat icon button that opens a messages dropdown on tap.
class ChatButton extends ConsumerStatefulWidget {
  final Color color;
  final int? unreadCount;
  final NavBarRole role;

  const ChatButton({
    super.key,
    required this.color,
    this.unreadCount,
    required this.role,
  });

  @override
  ConsumerState<ChatButton> createState() => _ChatButtonState();
}

class _ChatButtonState extends ConsumerState<ChatButton> {
  final _layerLink = LayerLink();
  OverlayEntry? _entry;
  bool _open = false;

  void _toggle() => _open ? _close() : _openDropdown();

  void _openDropdown() {
    ref.invalidate(paginatedConversationProvider);
    _entry = OverlayEntry(
      builder: (_) =>
          _ChatOverlay(link: _layerLink, onClose: _close, role: widget.role),
    );
    Overlay.of(context).insert(_entry!);
    setState(() => _open = true);
  }

  void _close() {
    _entry?.remove();
    _entry = null;
    if (mounted) setState(() => _open = false);
  }

  @override
  void dispose() {
    _close();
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
          padding: const EdgeInsets.all(6),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.chat_bubble_outline_rounded,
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
                      widget.unreadCount.toString(),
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

class _ChatOverlay extends StatelessWidget {
  final LayerLink link;
  final VoidCallback onClose;
  final NavBarRole role;

  const _ChatOverlay({
    required this.link,
    required this.onClose,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            behavior: HitTestBehavior.translucent,
            child: const SizedBox.expand(),
          ),
        ),
        CompositedTransformFollower(
          link: link,
          showWhenUnlinked: false,
          targetAnchor: Alignment.bottomRight,
          followerAnchor: Alignment.topRight,
          offset: const Offset(0, 4),
          child: Material(
            color: Colors.transparent,
            child: Consumer(
              builder: (ctx, ref, _) => _ChatCard(onClose: onClose, role: role),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Card ───────────────────────────────────────────────────────────────────────

class _ChatCard extends ConsumerWidget {
  final VoidCallback onClose;
  final NavBarRole role;

  const _ChatCard({required this.onClose, required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(paginatedConversationProvider);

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
                  'Messages',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.divider),

          // ── Conversation list ────────────────────────────────────────────
          Flexible(
            child: conversationsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (_, __) => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'Failed to load messages',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
              data: (paginatedState) {
                if (paginatedState.items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No messages yet',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  );
                }

                return CustomPaginatedListView<ConversationItem>(
                  items: paginatedState.items,
                  hasMore: !paginatedState.hasReachedMax,
                  isLoadingMore: paginatedState.isLoadingMore,
                  onLoadMore: () async {
                    await ref
                        .read(paginatedConversationProvider.notifier)
                        .fetchNextPage();
                  },
                  itemBuilder: (context, item) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ConversationTile(
                          item: item,
                          onTap: () {
                            onClose();
                            String route = '';
                            if (role == NavBarRole.provider) {
                              route = "${RouteNames.providerChat}/${item.id}";
                            }

                            if (role == NavBarRole.seeker) {
                              route = "${RouteNames.chat}/${item.id}";
                            }
                            if (context.mounted) context.go(route);
                          },
                        ),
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
              onClose();
              if (role == NavBarRole.provider) {
                context.go(RouteNames.providerChat);
              } else if (role == NavBarRole.seeker) {
                context.go(RouteNames.chat);
              }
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
                  'View All Messages',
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

class _ConversationTile extends StatelessWidget {
  final ConversationItem item;
  final VoidCallback? onTap;

  const _ConversationTile({required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasUnread = item.unreadCount > 0;
    final participantAvatar = item.otherParticipant.avatarUrl ?? '';
    final participantName = item.otherParticipant.name;

    return InkWell(
      onTap: onTap,
      child: Container(
        color: hasUnread ? AppColors.primaryLight.withValues(alpha: 0.5) : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.divider,
              backgroundImage: participantAvatar.isNotEmpty
                  ? NetworkImage(participantAvatar)
                  : null,
              child: participantAvatar.isEmpty
                  ? const Icon(
                      Icons.person_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    )
                  : null,
            ),
            const SizedBox(width: 12),

            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          participantName.isNotEmpty ? participantName : 'User',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        _formatTime(item.lastMessage.createdAt),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                  if (item.lastMessage.body.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.lastMessage.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: hasUnread
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontWeight: hasUnread
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Unread dot
            if (hasUnread)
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

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    final diff = DateTime.now().difference(dateTime);
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}
