import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/view/widget/admin_contacts_list.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_active_conversation_provider.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

class AdminChatPage extends ConsumerStatefulWidget {
  final Widget child; // GoRouter will inject the AdminConversationView here!
  final bool? isWarningThread;
  final String? selectedId;

  const AdminChatPage({
    super.key,
    required this.child,
    required this.isWarningThread,
    this.selectedId,
  });

  @override
  ConsumerState<AdminChatPage> createState() => _ChatLayoutState();
}

class _ChatLayoutState extends ConsumerState<AdminChatPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Updated signature to match the named parameters configuration coming from AdminContactsList
  void _switchAdminContact({
    required String messageType,
    required String id,
    required String recipientName,
    required String recipientProfileURL,
    required bool isClosed,
  }) {
    final isWarningThread = messageType == 'warning-threads';

    // Explicitly set active conversation state before triggering navigation
    ref
        .read(adminActiveConversationProvider.notifier)
        .setActive(id, isWarningThread: isWarningThread);

    context.go(
      Uri(path: '${RouteNames.adminMessages}/$messageType/$id').toString(),
      extra: {
        'recipientName': recipientName,
        'recipientProfileURL': recipientProfileURL,
        'isClosed': isClosed,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Row(
        spacing: 20,
        children: [
          AdminContactsList(
            selectedId: widget.selectedId,
            // Wired up smoothly to capture metadata from lists clicks
            onContactSelected: _switchAdminContact,
            searchController: _searchController,
          ),
          Expanded(
            // Direct GoRouter child mounting completely eliminates the nested Builder logic race condition
            child: widget.child,
          ),
        ],
      ),
    );
  }
}
