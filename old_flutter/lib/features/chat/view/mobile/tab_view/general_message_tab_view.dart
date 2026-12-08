import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_conversation/get_conversation_response_data.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/conversation_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/pagination_loading.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';

class GeneralMessageTabView extends ConsumerStatefulWidget {
  final Function(String)? onContactClicked;
  const GeneralMessageTabView({super.key, this.onContactClicked});

  @override
  ConsumerState<GeneralMessageTabView> createState() =>
      _GeneralMessageTabViewState();
}

class _GeneralMessageTabViewState extends ConsumerState<GeneralMessageTabView> {
  late final TextEditingController _searchController;
  final ScrollController _scrollController = ScrollController();

  void _onConversationTap(String conversationId) {
    if (widget.onContactClicked != null) {
      widget.onContactClicked!(conversationId);
      return;
    }
    final route = RouteNames.chatGeneralConversation.replaceFirst(
      ':conversationId',
      conversationId,
    );
    context.push(route);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(paginatedConversationProvider.notifier).fetchNextPage();
    }
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController.addListener(_onScroll);
    Future.microtask(() {
      ref.read(paginatedConversationProvider.notifier).refresh();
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
    final chatListAsync = ref.watch(paginatedConversationProvider);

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
              "Recent Messages",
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
                ref.read(conversationViewModelProvider.notifier).search(value);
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
              child: chatListAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
                data: (data) {
                  final contacts = data.items;

                  if (contacts.isEmpty) {
                    return const Center(child: Text('No conversations yet'));
                  }
                  return ListView.separated(
                    controller: _scrollController,
                    itemCount: contacts.length + (data.isLoadingMore ? 1 : 0),
                    separatorBuilder: (context, index) {
                      if (index >= contacts.length)
                        return const SizedBox.shrink();
                      return const Divider(
                        color: Color(0xFFF1F1F1),
                        height: 1,
                        thickness: 1,
                      );
                    },
                    itemBuilder: (context, index) {
                      if (index < contacts.length) {
                        final contact = contacts[index];
                        return _ChatListItem(
                          contact: contact,
                          onTap: () => _onConversationTap(contact.id),
                        );
                      } else {
                        return PaginationLoading();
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

class _ChatListItem extends StatelessWidget {
  final ConversationItem contact;
  final VoidCallback onTap;

  const _ChatListItem({required this.contact, required this.onTap});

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
    final hasUnread = contact.unreadCount > 0;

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
            ProfilePic(
              imageUrl: contact.otherParticipant.avatarUrl ?? '',
              placeholder: contact.otherParticipant.name,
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
                          contact.otherParticipant.name,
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
                            contact.unreadCount.toString(),
                            style: const TextStyle(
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
                          contact.lastMessage?.body ?? '',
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
                      if (contact.lastMessage != null)
                        Text(
                          _formatTime(contact.lastMessage!.createdAt),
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
