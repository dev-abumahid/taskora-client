import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_all_warning_threads/get_all_warning_threads_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/conversation_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';

class WarningMessageTabView extends ConsumerStatefulWidget {
  final Function(String)? onContactClicked;
  const WarningMessageTabView({super.key, this.onContactClicked});

  @override
  ConsumerState<WarningMessageTabView> createState() =>
      _WarningMessageTabViewState();
}

class _WarningMessageTabViewState extends ConsumerState<WarningMessageTabView> {
  late final TextEditingController _searchController;
  final ScrollController _scrollController = ScrollController();

  void _onWarningTap(String threadId) {
    if (widget.onContactClicked != null) {
      widget.onContactClicked!(threadId);
      return;
    }
    final route = RouteNames.chatWarningConversation.replaceFirst(
      ':threadId',
      threadId,
    );
    context.push(route);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(paginatedWarningThreadsProvider.notifier).fetchNextPage();
    }
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController.addListener(_onScroll);
    Future.microtask(() {
      ref.read(paginatedWarningThreadsProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final warningListAsync = ref.watch(paginatedWarningThreadsProvider);

    return SafeArea(
      child: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.screenHPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Warning Threads",
              style: TextStyle(
                fontSize: AppDimens.fontXl,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppDimens.md),
            PrimaryTextFormField(
              controller: _searchController,
              hint: "Search",
              fillColor: const Color(0xffE6F5F5),
              onChanged: (value) {
                ref
                    .read(warningThreadsConversationViewModelProvider.notifier)
                    .search(value);
              },
              prefixIcon: Padding(
                padding: const EdgeInsets.all(12.0),
                child: SvgPicture.asset(
                  "assets/icons/mobile/search_icon.svg",
                  width: 20,
                  height: 20,
                ),
              ),
            ),
            const SizedBox(height: AppDimens.lg),
            Expanded(
              child: warningListAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
                data: (state) {
                  final items = state.items;

                  if (items.isEmpty) {
                    return const Center(child: Text('No active warnings'));
                  }
                  return ListView.separated(
                    controller: _scrollController,
                    itemCount: items.length + (state.isLoadingMore ? 1 : 0),
                    separatorBuilder: (context, index) {
                      if (index >= items.length) return const SizedBox.shrink();
                      return const Divider(
                        color: Color(0xFFF1F1F1),
                        height: 1,
                        thickness: 1,
                      );
                    },
                    itemBuilder: (context, index) {
                      if (index < items.length) {
                        final item = items[index];
                        return _WarningThreadListItem(
                          item: item,
                          onTap: () => _onWarningTap(item.id),
                        );
                      } else {
                        return const PaginationLoading();
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WarningThreadListItem extends StatelessWidget {
  final WarningThreadItem item;
  final VoidCallback onTap;

  const _WarningThreadListItem({required this.item, required this.onTap});

  String _formatTime(DateTime dateTime) {
    final localTime = dateTime.toLocal();
    final hour = localTime.hour > 12
        ? localTime.hour - 12
        : (localTime.hour == 0 ? 12 : localTime.hour);
    final minute = localTime.minute.toString().padLeft(2, '0');
    final period = localTime.hour >= 12 ? 'pm' : 'am';
    return "$hour:$minute $period";
  }

  @override
  Widget build(BuildContext context) {
    // Following web logic, warnings unread count is hardcoded to 0 in tiles
    const unreadCount = 0;
    const hasUnread = unreadCount > 0;

    return InkWell(
      onTap: onTap,
      splashColor: const Color(0xFFFFF5F2),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimens.smMd,
          horizontal: AppDimens.sm,
        ),
        child: Row(
          children: [
            const ProfilePic(
              imageUrl: '', // Warnings usually show admin or placeholder
              placeholder: 'A',
              width: 56,
              height: 58,
              imageCircular: true,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Admin",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            fontSize: AppDimens.fontLg,
                          ),
                        ),
                      ),
                      if (hasUnread)
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            unreadCount.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "${item.reportRef}: ${item.lastMessageBody ?? ''}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                            fontSize: AppDimens.fontMd,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (item.lastMessageAt != null)
                        Text(
                          _formatTime(item.lastMessageAt!),
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppDimens.fontSm,
                          ),
                        ),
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
