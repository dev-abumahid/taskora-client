import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/searchbar.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/conversation_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_conversation/get_conversation_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_all_warning_threads/get_all_warning_threads_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_response_data.dart';

class ContactsList extends ConsumerStatefulWidget {
  final String? selectedId;
  final void Function(String id, String? messageType) onContactSelected;
  final TextEditingController searchController;

  const ContactsList({
    super.key,
    required this.selectedId,
    required this.onContactSelected,
    required this.searchController,
  });

  @override
  ConsumerState<ContactsList> createState() => _ContactsListState();
}

class _ContactsListState extends ConsumerState<ContactsList> {
  // Track open/collapsed section layouts dynamically
  bool _messagesExpanded = true;
  bool _warningsExpanded = true;
  bool _supportExpanded = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatAsync = ref.read(paginatedConversationProvider);
      final warningAsync = ref.read(paginatedWarningThreadsProvider);
      final supportAsync = ref.read(paginatedSupportTicketsProvider);

      if (!chatAsync.isLoading &&
          (chatAsync.value == null || chatAsync.value!.items.isEmpty)) {
        ref.read(conversationViewModelProvider.notifier).refresh();
      }
      if (!warningAsync.isLoading &&
          (warningAsync.value == null || warningAsync.value!.items.isEmpty)) {
        ref
            .read(warningThreadsConversationViewModelProvider.notifier)
            .refresh();
      }
      if (!supportAsync.isLoading &&
          (supportAsync.value == null || supportAsync.value!.items.isEmpty)) {
        ref
            .read(supportTicketsConversationViewModelProvider.notifier)
            .refresh();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalUnread =
        (ref.watch(paginatedConversationProvider).asData?.value.unreadCount ??
        0);

    // Dynamic layout wrapper: returns an Expanded flex container when expanded,
    // otherwise lets the component shrink naturally to wrap the closed header.
    Widget buildFlexSection({required bool isExpanded, required Widget child}) {
      return isExpanded ? Expanded(child: child) : child;
    }

    return Container(
      width: 320,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 15,
        children: [
          Row(
            children: [
              const Text(
                'Recent Messages',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 20,
                  color: Color(0xFF2C2D33),
                ),
              ),
              const Spacer(),
              if (totalUnread > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    totalUnread.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          CustomSearchBar(
            controller: widget.searchController,
            backgroundColor: const Color(0xFFEBF0FA),
            onDone: (value) {
              ref.read(conversationViewModelProvider.notifier).search(value);
              ref
                  .read(warningThreadsConversationViewModelProvider.notifier)
                  .search(value);
              ref
                  .read(supportTicketsConversationViewModelProvider.notifier)
                  .search(value);
            },
          ),

          Expanded(
            child: Column(
              spacing: 16,
              children: [
                // ─── SECTION 1: Normal Message Inbox ───
                buildFlexSection(
                  isExpanded: _messagesExpanded,
                  child: _RecentMessagesSection(
                    selectedId: widget.selectedId,
                    totalUnread:
                        (ref
                            .watch(paginatedConversationProvider)
                            .asData
                            ?.value
                            .unreadCount ??
                        0),
                    isExpanded: _messagesExpanded,
                    onToggleExpand: () =>
                        setState(() => _messagesExpanded = !_messagesExpanded),
                    onContactSelected: widget.onContactSelected,
                  ),
                ),

                // ─── SECTION 2: Warning Threads List ───
                buildFlexSection(
                  isExpanded: _warningsExpanded,
                  child: _WarningThreadsSection(
                    selectedId: widget.selectedId,
                    totalUnread: 0,
                    isExpanded: _warningsExpanded,
                    onToggleExpand: () =>
                        setState(() => _warningsExpanded = !_warningsExpanded),
                    onContactSelected: widget.onContactSelected,
                  ),
                ),

                // ─── SECTION 3: Support Tickets List ───
                buildFlexSection(
                  isExpanded: _supportExpanded,
                  child: _SupportTicketsSection(
                    selectedId: widget.selectedId,
                    totalUnread: 0,
                    isExpanded: _supportExpanded,
                    onToggleExpand: () =>
                        setState(() => _supportExpanded = !_supportExpanded),
                    onContactSelected: widget.onContactSelected,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// ISOLATED SUB-WIDGET SECTIONS WITH PAGINATED CONSUMPTION
// =========================================================================

class _RecentMessagesSection extends ConsumerWidget {
  final String? selectedId;
  final int totalUnread;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final void Function(String id, String? messageType) onContactSelected;

  const _RecentMessagesSection({
    required this.selectedId,
    required this.totalUnread,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onContactSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatListAsync = ref.watch(paginatedConversationProvider);

    return _buildSectionWrapper(
      title: "Direct Messages",
      count: totalUnread,
      isExpanded: isExpanded,
      onToggleExpand: onToggleExpand,
      onRefresh: () =>
          ref.read(conversationViewModelProvider.notifier).refresh(),
      child: chatListAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (state) {
          if (state.items.isEmpty) {
            return const Center(child: Text('No conversations yet'));
          }

          return CustomPaginatedListView<ConversationItem>(
            items: state.items,
            hasMore: !state.hasReachedMax,
            isLoadingMore: state.isLoadingMore,
            onLoadMore: () => ref
                .read(paginatedConversationProvider.notifier)
                .fetchNextPage(),
            itemBuilder: (context, item) {
              return _ContactTile(
                isSelected: item.id == selectedId,
                title: item.otherParticipant.name,
                subtitle: item.lastMessage?.body ?? '',
                avatarUrl: item.otherParticipant.avatarUrl ?? '',
                unreadCount: item.unreadCount,
                time: item.lastMessage?.createdAt,
                onTap: () => onContactSelected(item.id, null),
              );
            },
          );
        },
      ),
    );
  }
}

class _WarningThreadsSection extends ConsumerWidget {
  final String? selectedId;
  final int totalUnread;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final void Function(String id, String? messageType) onContactSelected;

  const _WarningThreadsSection({
    required this.selectedId,
    required this.totalUnread,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onContactSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warningThreadsAsync = ref.watch(paginatedWarningThreadsProvider);

    return _buildSectionWrapper(
      title: "Warning Threads",
      count: totalUnread,
      isExpanded: isExpanded,
      onToggleExpand: onToggleExpand,
      onRefresh: () => ref
          .read(warningThreadsConversationViewModelProvider.notifier)
          .refresh(),
      child: warningThreadsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (state) {
          if (state.items.isEmpty) {
            return const Center(child: Text('No active warnings'));
          }

          return CustomPaginatedListView<WarningThreadItem>(
            items: state.items,
            hasMore: !state.hasReachedMax,
            isLoadingMore: state.isLoadingMore,
            onLoadMore: () => ref
                .read(paginatedWarningThreadsProvider.notifier)
                .fetchNextPage(),
            itemBuilder: (context, item) {
              return _ContactTile(
                isSelected: item.id == selectedId,
                title: "Admin",
                subtitle: "${item.reportRef}: ${item.lastMessageBody}",
                avatarUrl: "",
                unreadCount: 0,
                time: item.lastMessageAt,
                onTap: () => onContactSelected(item.id, "warning-threads"),
              );
            },
          );
        },
      ),
    );
  }
}

class _SupportTicketsSection extends ConsumerWidget {
  final String? selectedId;
  final int totalUnread;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final void Function(String id, String? messageType) onContactSelected;

  const _SupportTicketsSection({
    required this.selectedId,
    required this.totalUnread,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onContactSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supportTicketsAsync = ref.watch(paginatedSupportTicketsProvider);

    return _buildSectionWrapper(
      title: "Support Tickets",
      count: totalUnread,
      isExpanded: isExpanded,
      onToggleExpand: onToggleExpand,
      onRefresh: () => ref
          .read(supportTicketsConversationViewModelProvider.notifier)
          .refresh(),
      child: supportTicketsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (state) {
          if (state.items.isEmpty) {
            return const Center(child: Text('No open tickets'));
          }

          return CustomPaginatedListView<SupportTicketItem>(
            items: state.items,
            hasMore: !state.hasReachedMax,
            isLoadingMore: state.isLoadingMore,
            onLoadMore: () => ref
                .read(paginatedSupportTicketsProvider.notifier)
                .fetchNextPage(),
            itemBuilder: (context, item) {
              return _ContactTile(
                isSelected: item.id == selectedId,
                title: item.subject,
                subtitle: item.lastMessageBody ?? '',
                avatarUrl: "",
                unreadCount: item.unreadCount ?? 0,
                time: item.lastMessageAt ?? item.createdAt,
                onTap: () => onContactSelected(item.id, "support-tickets"),
              );
            },
          );
        },
      ),
    );
  }
}

// =========================================================================
// HELPER REUSABLE SUB-LAYOUT COMPONENTS
// =========================================================================

Widget _buildSectionWrapper({
  required String title,
  required int count,
  required bool isExpanded,
  required VoidCallback onToggleExpand,
  required VoidCallback onRefresh,
  required Widget child,
}) {
  return Container(
    decoration: BoxDecoration(
      color: const Color(0xFFFBFBFD),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFECEFF3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
          child: Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF2C2D33),
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    count.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              IconButton(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh, size: 16),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: onToggleExpand,
                icon: Icon(
                  isExpanded ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: Colors.grey.shade600,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
        if (isExpanded) ...[
          const Divider(height: 1, color: Color(0xFFECEFF3)),
          Expanded(child: child),
        ],
      ],
    ),
  );
}

// =========================================================================
// CUSTOM PAGINATED LIST VIEW COMPONENT
// =========================================================================

class CustomPaginatedListView<T> extends StatefulWidget {
  final List<T> items;
  final bool hasMore;
  final bool isLoadingMore;
  final Future<void> Function() onLoadMore;
  final Widget Function(BuildContext context, T item) itemBuilder;

  const CustomPaginatedListView({
    super.key,
    required this.items,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    required this.itemBuilder,
  });

  @override
  State<CustomPaginatedListView<T>> createState() =>
      _CustomPaginatedListViewState<T>();
}

class _CustomPaginatedListViewState<T>
    extends State<CustomPaginatedListView<T>> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    if (!widget.hasMore || widget.isLoadingMore) {
      return;
    }
    final position = _controller.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      widget.onLoadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _controller,
      padding: EdgeInsets.zero,
      itemCount: widget.items.length + (widget.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= widget.items.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return widget.itemBuilder(context, widget.items[index]);
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

// =========================================================================
// CONTACT TILE RENDERER
// =========================================================================

class _ContactTile extends StatelessWidget {
  final bool isSelected;
  final String title;
  final String subtitle;
  final String avatarUrl;
  final int unreadCount;
  final DateTime? time;
  final VoidCallback onTap;

  const _ContactTile({
    required this.isSelected,
    required this.title,
    required this.subtitle,
    required this.avatarUrl,
    required this.unreadCount,
    this.time,
    required this.onTap,
  });

  String _formatTime(DateTime date) {
    final localDate = date.toLocal();
    final hour = localDate.hour % 12 == 0 ? 12 : localDate.hour % 12;
    final minute = localDate.minute.toString().padLeft(2, '0');
    final period = localDate.hour >= 12 ? 'PM' : 'AM';
    return "$hour:$minute $period";
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          border: const Border(
            bottom: BorderSide(color: Color(0xFFF1F1F1), width: 1),
          ),
        ),
        child: Row(
          spacing: 12,
          children: [
            ProfilePic(
              imageUrl: avatarUrl,
              placeholder: title,
              width: 36,
              height: 36,
              imageCircular: true,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                            fontSize: AppDimens.fontMd,
                          ),
                        ),
                      ),
                      if (unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            unreadCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                            fontSize: AppDimens.fontSm,
                          ),
                        ),
                      ),
                      if (time != null) ...[
                        const SizedBox(width: 4),
                        Text(
                          _formatTime(time!),
                          style: const TextStyle(
                            color: Color(0xFF9E9E9E),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
