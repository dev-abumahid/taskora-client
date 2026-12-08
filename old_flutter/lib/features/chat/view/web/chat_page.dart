import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/general_conversation_page.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/support_conversation_page.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/tab_view/general_message_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/tab_view/support_message_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/tab_view/warning_message_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/warning_conversation_page.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/contacts_list.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/conversation_view.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/conversation_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/message_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/tab_bars/custom_tab_view.dart';

class ChatShell extends ConsumerStatefulWidget {
  final Widget child;
  final String? selectedConversationId;
  final String? messageType;
  const ChatShell({
    super.key,
    required this.child,
    this.messageType,
    this.selectedConversationId,
  });

  @override
  ConsumerState<ChatShell> createState() => _ChatShellState();
}

class _ChatShellState extends ConsumerState<ChatShell> {
  @override
  void initState() {
    super.initState();
  }

  void switchMobileContact(String conversationId, String? messageType) {
    final location = GoRouterState.of(context).uri.path;
    final isProvider = location.startsWith('/provider');

    switch (messageType) {
      case null:
        final route = isProvider
            ? '/provider/chat/$conversationId'
            : '/chat/$conversationId';
        context.go(route);
        break;

      case "warning-threads":
        final route = isProvider
            ? '/provider/chat/warning-threads/$conversationId'
            : '/chat/warning-threads/$conversationId';
        context.go(route);
        break;

      case "support-tickets":
        final route = isProvider
            ? '/provider/chat/support-tickets/$conversationId'
            : '/chat/support-tickets/$conversationId';
        context.go(route);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final completenessAsync = ref.watch(providerCompletenessViewModelProvider);

    return completenessAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(body: Center(child: Text('Error: $err'))),
      data: (completenessData) {
        final isProfileComplete = completenessData?.profile == "completed";

        if (isProfileComplete) {
          if (LayoutUtils.isMobileOrTablet(context)) {
            if (widget.selectedConversationId != null) {
              switch (widget.messageType) {
                case null:
                  return GeneralConversationPage(
                    conversationId: widget.selectedConversationId!,
                  );
                case "warning-threads":
                  return WarningConversationPage(
                    threadId: widget.selectedConversationId!,
                  );
                case "support-tickets":
                  return SupportConversationPage(
                    ticketId: widget.selectedConversationId!,
                  );
              }
            }

            return SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: CustomTabView(
                tabs: const ["General", "Warning", "Support"],
                pages: [
                  GeneralMessageTabView(
                    onContactClicked: (conversationID) {
                      switchMobileContact(conversationID, null);
                    },
                  ),
                  WarningMessageTabView(
                    onContactClicked: (conversationID) {
                      switchMobileContact(conversationID, "warning-threads");
                    },
                  ),
                  SupportMessageTabView(
                    onContactClicked: (conversationID) {
                      switchMobileContact(conversationID, "support-tickets");
                    },
                  ),
                ],
              ),
            );
          }

          return ChatLayout(
            selectedConversationId: widget.selectedConversationId,
            messageType: widget.messageType,
            child: widget.child,
          );
        }

        return Scaffold(
          body: const Center(
            child: Text(
              'Please complete your profile to access messages.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }
}

class ChatLayout extends ConsumerStatefulWidget {
  final Widget child;
  final String? selectedConversationId;
  final String? messageType;
  const ChatLayout({
    super.key,
    required this.child,
    this.messageType,
    this.selectedConversationId,
  });

  @override
  ConsumerState<ChatLayout> createState() => _ChatLayoutState();
}

class _ChatLayoutState extends ConsumerState<ChatLayout> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();

    Future.microtask(() {
      if (widget.selectedConversationId == null) {
        ref.invalidate(paginatedConversationProvider);
        ref.invalidate(paginatedSupportTicketsProvider);
        ref.invalidate(paginatedWarningThreadsProvider);
      }

      final id = widget.selectedConversationId;
      if (id != null && widget.messageType == null) {
        ref.read(messagesViewModelProvider(id));
        ref.read(conversationViewModelProvider.notifier).switchConversation(id);
      }
    });
  }

  @override
  void didUpdateWidget(ChatLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedConversationId != oldWidget.selectedConversationId &&
        widget.selectedConversationId != null &&
        widget.messageType == null) {
      ref
          .read(conversationViewModelProvider.notifier)
          .switchConversation(widget.selectedConversationId!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // 🟢 Updated to accept ChatCategory from ContactsList
  void _switchContact(String conversationId, String? messageType) {
    final location = GoRouterState.of(context).uri.path;
    final isProvider = location.startsWith('/provider');

    switch (messageType) {
      case null:
        // 🟢 FIX: Routes cleanly to /chat/:roomId (or /provider/chat/:roomId) without injecting a 'normal' type string
        final route = isProvider
            ? '/provider/chat/$conversationId'
            : '/chat/$conversationId';
        context.go(route);
        break;

      case "warning-threads":
        final route = isProvider
            ? '/provider/chat/warning-threads/$conversationId'
            : '/chat/warning-threads/$conversationId';
        context.go(route);
        break;

      case "support-tickets":
        final route = isProvider
            ? '/provider/chat/support-tickets/$conversationId'
            : '/chat/support-tickets/$conversationId';
        context.go(route);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Row(
        spacing: 20,
        children: [
          ContactsList(
            selectedId: widget.selectedConversationId,
            onContactSelected: _switchContact,
            searchController: _searchController,
          ),
          Expanded(
            child: ConversationView(
              selectedConversationId: widget.selectedConversationId,
              messageType: widget.messageType,
            ),
          ),
        ],
      ),
    );
  }
}
