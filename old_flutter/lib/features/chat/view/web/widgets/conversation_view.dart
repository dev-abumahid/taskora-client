import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mime/mime.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/st_message_viewmodel.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_message/post_message_request.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/attachment_preview.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/message_bubble.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/send_message_button.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/active_conversation_provider.dart'; // 🟢 Points to unified manager
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/message_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

// Consolidated Feature Dependencies
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/wt_message_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/view/widget/admin_message_bubble.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_response.dart';

const _imageExtensions = ['jpg', 'jpeg', 'png', 'webp'];
const _docExtensions = ['pdf', 'doc', 'docx', 'txt'];

class ConversationView extends ConsumerStatefulWidget {
  final String? selectedConversationId;
  final String? messageType;

  const ConversationView({
    super.key,
    this.selectedConversationId,
    this.messageType,
  });

  @override
  ConsumerState<ConversationView> createState() => _ConversationViewState();
}

class _ConversationViewState extends ConsumerState<ConversationView> {
  late final TextEditingController _messageController;
  late final ScrollController _scrollController;
  List<PlatformFile> attachments = [];
  bool _isSending = false;

  Future<GetAdminReceipentInfoByConversationidResponse>? _adminRecipientFuture;

  // 🟢 Computed helpers mapped directly to the unified ChatCategory enum
  bool get _isWarningType => widget.messageType == 'warning-threads';
  bool get _isSupportType => widget.messageType == 'support-tickets';
  bool get _isAdminContext => _isWarningType || _isSupportType;

  ChatCategory get _currentCategory {
    if (_isWarningType) return ChatCategory.warningThread;
    if (_isSupportType) return ChatCategory.supportTicket;
    return ChatCategory.normal;
  }

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _scrollController = ScrollController()..addListener(_onScroll);
    Future.microtask(() => _initializeConversation());
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final currentId =
          widget.selectedConversationId ??
          ref.read(activeConversationProvider)?.id;
      if (currentId == null) return;

      if (_isWarningType) {
        ref
            .read(
              warningMessagesViewModelProvider((
                isWarningThread: true,
                id: currentId,
              )).notifier,
            )
            .fetchNextPage();
      } else if (_isSupportType) {
        ref
            .read(
              supportTicketsViewModelProvider((
                isWarningThread: false,
                id: currentId,
              )).notifier,
            )
            .fetchNextPage();
      } else {
        ref.read(messagesViewModelProvider(currentId).notifier).fetchNextPage();
      }
    }
  }

  @override
  void didUpdateWidget(ConversationView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedConversationId != oldWidget.selectedConversationId ||
        widget.messageType != oldWidget.messageType) {
      Future.microtask(() => _initializeConversation());
    }
  }

  void _initializeConversation() {
    if (!mounted) return;

    final conversationId = widget.selectedConversationId;
    if (conversationId == null) {
      // 👇 Add this
      ref
          .read(activeConversationProvider.notifier)
          .setActive(null, category: ChatCategory.normal);
      return;
    }

    // 🟢 Registering actively open context to unified provider (sockets managed automatically internally)
    ref
        .read(activeConversationProvider.notifier)
        .setActive(conversationId, category: _currentCategory);

    // Fetching metadata for Admin Contexts (Warnings / Tickets)
    if (_isAdminContext) {
      if (_isWarningType) {
        _adminRecipientFuture = ref
            .read(
              warningMessagesViewModelProvider((
                isWarningThread: true,
                id: conversationId,
              )).notifier,
            )
            .getAdminReceipentInfoByConversationId();
      } else if (_isSupportType) {
        _adminRecipientFuture = ref
            .read(
              supportTicketsViewModelProvider((
                isWarningThread: false,
                id: conversationId,
              )).notifier,
            )
            .getAdminReceipentInfoByConversationId();
      }
    }

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();

    // 🟢 Force a hard invalidation of active states so old IDs don't bleed into new page loads
    ref.invalidate(activeConversationProvider);
    super.dispose();
  }

  Future<void> _handleSend(String conversationId) async {
    final text = _messageController.text.trim();
    if (text.isEmpty && attachments.isEmpty) return;

    if (_isSending) return;
    setState(() => _isSending = true);

    try {
      final helper = FileUploadHelper();

      if (_isAdminContext) {
        List<String>? uploadedUrls;
        if (attachments.isNotEmpty) {
          final uploadResults = await helper.uploadRawFiles(
            files: attachments
                .map((final f) => (bytes: f.bytes!, fileName: f.name))
                .toList(),
            folder: _isWarningType
                ? StorageFolder.warningThreads
                : StorageFolder.support,
          );
          uploadedUrls = uploadResults.map((final r) => r.blobUrl).toList();
        }

        if (_isWarningType) {
          await ref
              .read(
                warningMessagesViewModelProvider((
                  isWarningThread: true,
                  id: conversationId,
                )).notifier,
              )
              .sendMessage(body: text, attachments: uploadedUrls);
        } else if (_isSupportType) {
          await ref
              .read(
                supportTicketsViewModelProvider((
                  isWarningThread: false,
                  id: conversationId,
                )).notifier,
              )
              .sendMessage(body: text, attachments: uploadedUrls);
        }
      } else {
        List<PostMessageAttachment>? normalAttachments;
        if (attachments.isNotEmpty) {
          final uploadResults = await helper.uploadRawFiles(
            files: attachments
                .map((final f) => (bytes: f.bytes!, fileName: f.name))
                .toList(),
            folder: StorageFolder.conversations,
          );
          normalAttachments = uploadResults
              .map(
                (final r) => PostMessageAttachment(
                  url: r.blobUrl,
                  name: r.originalFileName ?? '',
                  mimeType:
                      lookupMimeType(r.originalFileName ?? '') ??
                      'application/octet-stream',
                ),
              )
              .toList();
        }

        await ref
            .read(messagesViewModelProvider(conversationId).notifier)
            .sendMessage(message: text, attachments: normalAttachments);
      }

      _messageController.clear();
      if (mounted) setState(() => attachments = []);
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();

    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final day = days[localDate.weekday - 1];

    final hour = localDate.hour % 12 == 0 ? 12 : localDate.hour % 12;
    final minute = localDate.minute.toString().padLeft(2, '0');
    final period = localDate.hour >= 12 ? 'PM' : 'AM';

    return "$day $hour:$minute $period";
  }

  @override
  Widget build(BuildContext context) {
    // 1. Resolve active room ID cleanly from our updated type-safe system
    final currentId =
        widget.selectedConversationId ??
        ref.watch(activeConversationProvider)?.id;

    if (currentId == null) {
      return const Center(child: Text("Select a conversation"));
    }

    // ─── CASE 1: WARNING THREADS ───
    if (_isWarningType) {
      final messagesAsync = ref.watch(
        warningMessagesViewModelProvider((
          isWarningThread: true,
          id: currentId,
        )),
      );

      if (_adminRecipientFuture == null) {
        return const Center(child: CircularProgressIndicator());
      }

      return FutureBuilder<GetAdminReceipentInfoByConversationidResponse>(
        future: _adminRecipientFuture,
        key: ValueKey('warning-$currentId'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final recipient = snapshot.data?.data;

          return _buildChatInterface(
            name: recipient?.name ?? "User",
            email: recipient?.email ?? "User Email",
            avatarUrl: recipient?.avatarUrl ?? "",
            isAdmin: true,
            isClosed: recipient?.isClosed ?? false,
            activeId: currentId,
            messagesListWidget: _buildAdminMessageList(
              messagesAsync,
              currentId,
            ),
          );
        },
      );
    }

    // ─── CASE 2: SUPPORT TICKETS ───
    if (_isSupportType) {
      final messagesAsync = ref.watch(
        supportTicketsViewModelProvider((
          isWarningThread: false,
          id: currentId,
        )),
      );

      if (_adminRecipientFuture == null) {
        return const Center(child: CircularProgressIndicator());
      }

      return FutureBuilder<GetAdminReceipentInfoByConversationidResponse>(
        future: _adminRecipientFuture,
        key: ValueKey('support-$currentId'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final recipient = snapshot.data?.data;

          return _buildChatInterface(
            name: recipient?.name ?? "User",
            email: recipient?.email ?? "User Email",
            avatarUrl: recipient?.avatarUrl ?? "",
            isAdmin: true,
            isClosed: recipient?.isClosed ?? false,
            activeId: currentId,
            messagesListWidget: _buildAdminMessageList(
              messagesAsync,
              currentId,
            ),
          );
        },
      );
    }

    // ─── CASE 3: NORMAL CONVERSATIONS ───
    final recipientSnapshot = ref.watch(recipientInfoProvider(currentId));
    final messagesAsync = ref.watch(messagesViewModelProvider(currentId));

    return recipientSnapshot.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error loading details: $err')),
      data: (snapshot) {
        return _buildChatInterface(
          name: snapshot.data?.name ?? "User",
          email: snapshot.data?.email ?? "User Email",
          avatarUrl: snapshot.data?.avatarUrl ?? "",
          isAdmin: false,
          isClosed: snapshot.data?.isDeleted ?? false,
          activeId: currentId,
          messagesListWidget: _buildNormalMessageList(messagesAsync, currentId),
        );
      },
    );
  }

  Widget _buildChatInterface({
    required final String name,
    required final String email,
    required final String avatarUrl,
    required final bool isClosed,
    required final bool isAdmin,
    required final String activeId,
    required final Widget messagesListWidget,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColors.surface,
      ),
      child: Column(
        spacing: 15,
        children: [
          Row(
            children: [
              ProfilePic(
                imageUrl: avatarUrl,
                placeholder: name,
                width: 60,
                height: 60,
                imageCircular: true,
              ),
              const SizedBox(width: AppDimens.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 18,
                      color: Color(0xFF0E0E0E),
                    ),
                  ),
                  Text(
                    email,
                    style: const TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      color: Color(0xFF0E0E0E),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 1, color: AppColors.divider),
          Expanded(child: messagesListWidget),

          isClosed
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      (isAdmin)
                          ? "This thread has been closed by admin"
                          : "The user is not available",
                    ),
                  ),
                )
              : _buildMessageInputSection(activeId),
        ],
      ),
    );
  }

  Widget _buildAdminMessageList(
    final AsyncValue<List<dynamic>> messagesAsync,
    final String activeId,
  ) {
    final bool isLoadingMore = _isWarningType
        ? ref.watch(
            warningMessagesViewModelProvider((
              isWarningThread: true,
              id: activeId,
            )).select((s) => s.isLoading),
          )
        : ref.watch(
            supportTicketsViewModelProvider((
              isWarningThread: false,
              id: activeId,
            )).select((s) => s.isLoading),
          );

    return messagesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (final err, final _) => Center(child: Text('Error: $err')),
      data: (final messages) {
        if (messages.isEmpty) return const Center(child: Text('No Messages'));
        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(AppDimens.pageHPadding),
          reverse: true,
          itemCount: messages.length + 1,
          itemBuilder: (final context, final index) {
            if (index == messages.length) {
              return isLoadingMore
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : const SizedBox.shrink();
            }

            final m = messages[index];
            return AdminMessageBubble(
              isMe: m.senderType != 'admin',
              message: m.body ?? '',
              time: _formatDate(m.createdAt),
              attachments: m.attachments,
            );
          },
        );
      },
    );
  }

  Widget _buildNormalMessageList(
    final AsyncValue<List<dynamic>> messagesAsync,
    final String activeId,
  ) {
    final currentUserId = Supabase.instance.client.auth.currentUser?.id;
    final isLoadingMore = ref.watch(
      messagesViewModelProvider(activeId).select((s) => s.isLoading),
    );

    return messagesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (final err, final _) => Center(child: Text('Error: $err')),
      data: (final messages) {
        if (messages.isEmpty) {
          return const Center(
            child: Text(
              'No Messages',
              style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
            ),
          );
        }
        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(AppDimens.pageHPadding),
          reverse: true,
          itemCount: messages.length + 1,
          itemBuilder: (final context, final index) {
            if (index == messages.length) {
              return isLoadingMore
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : const SizedBox.shrink();
            }

            final message = messages[index];
            return MessageBubble(
              isMe: message.senderId == currentUserId,
              message: message.body,
              time: _formatDate(message.createdAt),
              status: (message.isRead ?? false) ? 'seen' : 'sent',
              attachments: message.attachments,
              jobPreview: message.jobPreview,
            );
          },
        );
      },
    );
  }

  Widget _buildMessageInputSection(final String activeId) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: const Color(0xFFB9B9B9)),
      ),
      child: Column(
        children: [
          if (attachments.isNotEmpty) ...[
            AttachmentPreview(
              attachments: attachments,
              onRemove: (final index) => setState(() {
                attachments.removeAt(index);
              }),
            ),
          ],
          Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: _isAdminContext
                    ? const Icon(
                        Icons.attach_file_rounded,
                        color: AppColors.textSecondary,
                        size: 24,
                      )
                    : const ReusableSvgImage(
                        assetPath: "assets/icons/attachment_icon.svg",
                      ),
                onPressed: () async {
                  final result = await FilePicker.pickFiles(
                    type: FileType.custom,
                    allowMultiple: true,
                    withData: true,
                    allowedExtensions: [..._imageExtensions, ..._docExtensions],
                  );
                  if (result != null) {
                    setState(() {
                      for (final file in result.files) {
                        if (!attachments.any(
                          (final a) =>
                              a.name == file.name && a.size == file.size,
                        )) {
                          attachments.add(file);
                        }
                      }
                    });
                  }
                },
              ),
              Expanded(
                child: TextField(
                  controller: _messageController,
                  onSubmitted: (final _) =>
                      _isSending ? null : _handleSend(activeId),
                  decoration: const InputDecoration(
                    isDense: true,
                    hoverColor: Colors.transparent,
                    hintText: 'Your message',
                    hintStyle: TextStyle(
                      color: Color(0xFF676767),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppDimens.md,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _messageController,
                builder: (final context, final value, final child) {
                  return SendMessageButton(
                    enabled:
                        (value.text.trim().isNotEmpty ||
                            attachments.isNotEmpty) &&
                        !_isSending,
                    onPressed: () => _handleSend(activeId),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
