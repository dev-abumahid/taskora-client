import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_support_tickets/get_all_support_tickets_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_all_admin_warning_threads/get_all_admin_warning_threads_response_data.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_conversation_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/searchbar.dart';

class AdminContactsList extends ConsumerStatefulWidget {
  final String? selectedId;

  final void Function({
    required String messageType,
    required String id,
    required String recipientName,
    required String recipientProfileURL,
    required bool isClosed,
  })
  onContactSelected;

  final TextEditingController searchController;

  const AdminContactsList({
    super.key,
    required this.selectedId,
    required this.onContactSelected,
    required this.searchController,
  });

  @override
  ConsumerState<AdminContactsList> createState() => _AdminContactsListState();
}

class _AdminContactsListState extends ConsumerState<AdminContactsList> {
  // Expansion toggle states for each admin section
  bool _supportExpanded = true;
  bool _warningsExpanded = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final supportState = ref.read(paginatedAdminSupportTicketsProvider).value;
      final warningState = ref.read(paginatedAdminWarningThreadsProvider).value;

      if (supportState == null || supportState.items.isEmpty) {
        ref
            .read(adminSupportTicketsConversationViewModelProvider.notifier)
            .refresh();
      }

      if (warningState == null || warningState.items.isEmpty) {
        ref
            .read(adminWarningThreadsConversationViewModelProvider.notifier)
            .refresh();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final supportTicketsAsync = ref.watch(paginatedAdminSupportTicketsProvider);
    final warningThreadsAsync = ref.watch(paginatedAdminWarningThreadsProvider);

    // Section-specific unread tallies
    final supportUnread = supportTicketsAsync.asData?.value.unreadCount ?? 0;
    final warningUnread = warningThreadsAsync.asData?.value.unreadCount ?? 0;
    final totalUnread = supportUnread + warningUnread;

    // Helper layout builder to accurately manage Expanded heights or tight collapses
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
              ref
                  .read(
                    adminSupportTicketsConversationViewModelProvider.notifier,
                  )
                  .search(value);
              ref
                  .read(
                    adminWarningThreadsConversationViewModelProvider.notifier,
                  )
                  .search(value);
            },
          ),

          Expanded(
            child: Column(
              spacing: 16,
              children: [
                // ─── SECTION 1: Support Tickets List ───
                buildFlexSection(
                  isExpanded: _supportExpanded,
                  child: _buildSectionWrapper(
                    title: "Support Tickets",
                    count: supportUnread,
                    isExpanded: _supportExpanded,
                    onToggleExpand: () =>
                        setState(() => _supportExpanded = !_supportExpanded),
                    onRefresh: () => ref
                        .read(
                          adminSupportTicketsConversationViewModelProvider
                              .notifier,
                        )
                        .refresh(),
                    child: supportTicketsAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (err, _) => Center(child: Text('Error: $err')),
                      data: (paginationState) {
                        final tickets = paginationState.items;
                        if (tickets.isEmpty) {
                          return const Center(
                            child: Text('No support tickets yet'),
                          );
                        }
                        return CustomPaginatedListView<SupportTicketItem>(
                          items: tickets,
                          hasMore: !paginationState.hasReachedMax,
                          isLoadingMore: paginationState.isLoadingMore,
                          onLoadMore: () => ref
                              .read(
                                paginatedAdminSupportTicketsProvider.notifier,
                              )
                              .fetchNextPage(),
                          itemBuilder: (context, ticket) {
                            final bool isSelected =
                                ticket.id == widget.selectedId;
                            return _buildContactTile(
                              isSelected: isSelected,
                              title: ticket.senderName,
                              subtitle: ticket.lastMessageBody ?? "",
                              avatarUrl: ticket.senderAvatarUrl ?? "",
                              unreadCount: ticket.unreadCount ?? 0,
                              onTap: () => widget.onContactSelected(
                                messageType: 'support-tickets',
                                id: ticket.id,
                                recipientName: ticket.senderName,
                                recipientProfileURL:
                                    ticket.senderAvatarUrl ?? '',
                                isClosed: false,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),

                // ─── SECTION 2: Warning Threads List ───
                buildFlexSection(
                  isExpanded: _warningsExpanded,
                  child: _buildSectionWrapper(
                    title: "Warning Threads",
                    count: warningUnread,
                    isExpanded: _warningsExpanded,
                    onToggleExpand: () =>
                        setState(() => _warningsExpanded = !_warningsExpanded),
                    onRefresh: () => ref
                        .read(
                          adminWarningThreadsConversationViewModelProvider
                              .notifier,
                        )
                        .refresh(),
                    child: warningThreadsAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (err, _) => Center(child: Text('Error: $err')),
                      data: (paginationState) {
                        final threads = paginationState.items;
                        if (threads.isEmpty) {
                          return const Center(
                            child: Text('No warning threads yet'),
                          );
                        }
                        return CustomPaginatedListView<AdminWarningThreadItem>(
                          items: threads,
                          hasMore: !paginationState.hasReachedMax,
                          isLoadingMore: paginationState.isLoadingMore,
                          onLoadMore: () => ref
                              .read(
                                paginatedAdminWarningThreadsProvider.notifier,
                              )
                              .fetchNextPage(),
                          itemBuilder: (context, thread) {
                            final bool isSelected =
                                thread.threadId == widget.selectedId;
                            return _buildContactTile(
                              isSelected: isSelected,
                              title: thread.recipientName,
                              subtitle: thread.lastUserMessageSnippet,
                              avatarUrl: thread.recipientAvatarUrl ?? "",
                              unreadCount: thread.unreadCount ?? 0,
                              onTap: () => widget.onContactSelected(
                                messageType: 'warning-threads',
                                id: thread.threadId,
                                recipientName: thread.recipientName,
                                recipientProfileURL:
                                    thread.recipientAvatarUrl ?? '',
                                isClosed: thread.isClosed,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 4.0,
            ),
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

  Widget _buildContactTile({
    required bool isSelected,
    required String title,
    required String subtitle,
    required String avatarUrl,
    required int unreadCount,
    required VoidCallback onTap,
  }) {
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
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                      fontSize: AppDimens.fontSm,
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
}
