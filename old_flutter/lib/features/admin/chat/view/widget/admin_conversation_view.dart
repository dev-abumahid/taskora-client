import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/view/widget/admin_message_bubble.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_wt_message_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'dart:html' as html;
import 'dart:typed_data';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/post_close_warning_thread/post_close_warning_thread_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_sm_message_export/get_sm_message_export_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_wt_message_export/get_wt_message_export_request_model.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/attachment_preview.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/send_message_button.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_active_conversation_provider.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_chat_repository.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_conversation_viewmodel.dart';
import 'package:service_marketplace_au_frontend/core/services/socket_io_service.dart';

// Import both specialized message ViewModels explicitly
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_st_message_viewmodel.dart';

// Explicitly import recipient response mapping models
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_response.dart';

const _imageExtensions = ['jpg', 'jpeg', 'png', 'webp'];
const _docExtensions = ['pdf', 'doc', 'docx', 'txt'];

class AdminConversationView extends ConsumerStatefulWidget {
  final bool isWarningThread;
  final String? selectedId;

  const AdminConversationView({
    super.key,
    required this.isWarningThread,
    required this.selectedId,
  });

  @override
  ConsumerState<AdminConversationView> createState() =>
      _ConversationViewState();
}

class _ConversationViewState extends ConsumerState<AdminConversationView> {
  late final TextEditingController _messageController;
  List<PlatformFile> attachments = [];
  bool _isSending = false;
  String? _lastJoinedId;

  // 🟢 Cached future ensures header metadata renders cleanly without reload blinks
  Future<GetAdminReceipentInfoByConversationidResponse>? _recipientFuture;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    Future.microtask(() => _initializeConversation());
  }

  @override
  void didUpdateWidget(AdminConversationView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedId != oldWidget.selectedId ||
        widget.isWarningThread != oldWidget.isWarningThread) {
      Future.microtask(() => _initializeConversation());
    }
  }

  void _fetchRecipientInfo(String conversationId) {
    setState(() {
      if (widget.isWarningThread) {
        _recipientFuture = ref
            .read(
              adminWarningMessagesViewModelProvider((
                isWarningThread: true,
                id: conversationId,
              )).notifier,
            )
            .getAdminReceipentInfoByConversationId();
      } else {
        _recipientFuture = ref
            .read(
              adminSupportTicketsViewModelProvider((
                isWarningThread: false,
                id: conversationId,
              )).notifier,
            )
            .getAdminReceipentInfoByConversationId();
      }
    });
  }

  void _initializeConversation() {
    final conversationId = widget.selectedId;
    if (conversationId == null) return;

    if (_lastJoinedId != null && _lastJoinedId != conversationId) {
      if (widget.isWarningThread) {
        SocketIoService.instance.socket?.emit(
          'leave-warning-thread',
          _lastJoinedId!,
        );
      } else {
        SocketIoService.instance.socket?.emit(
          'leave-support-ticket',
          _lastJoinedId!,
        );
      }
    }

    ref
        .read(adminActiveConversationProvider.notifier)
        .setActive(conversationId, isWarningThread: widget.isWarningThread);

    if (widget.isWarningThread) {
      SocketIoService.instance.joinWarningThread(conversationId);
    } else {
      SocketIoService.instance.joinSupportTicket(conversationId);
    }

    // Refactor: Use the helper to initialize recipient info
    _fetchRecipientInfo(conversationId);

    _lastJoinedId = conversationId;
  }

  @override
  void dispose() {
    _messageController.dispose();
    if (_lastJoinedId != null) {
      if (widget.isWarningThread) {
        SocketIoService.instance.socket?.emit(
          'leave-warning-thread',
          _lastJoinedId!,
        );
      } else {
        SocketIoService.instance.socket?.emit(
          'leave-support-ticket',
          _lastJoinedId!,
        );
      }
    }
    ref
        .read(adminActiveConversationProvider.notifier)
        .setActive(null, isWarningThread: false);
    super.dispose();
  }

  Future<void> _handleSend(String conversationId) async {
    final text = _messageController.text.trim();
    if (text.isEmpty && attachments.isEmpty) return;

    if (_isSending) return;
    setState(() => _isSending = true);

    try {
      List<String>? uploadedAttachmentUrls;

      if (attachments.isNotEmpty) {
        final helper = FileUploadHelper();
        final uploadResults = await helper.uploadRawFiles(
          files: attachments
              .map((f) => (bytes: f.bytes!, fileName: f.name))
              .toList(),
          folder: widget.isWarningThread
              ? StorageFolder.warningThreads
              : StorageFolder.support,
        );
        uploadedAttachmentUrls = uploadResults.map((r) => r.blobUrl).toList();
      }

      if (widget.isWarningThread) {
        await ref
            .read(
              adminWarningMessagesViewModelProvider((
                isWarningThread: true,
                id: conversationId,
              )).notifier,
            )
            .adminSendMessage(body: text, attachments: uploadedAttachmentUrls);
      } else {
        await ref
            .read(
              adminSupportTicketsViewModelProvider((
                isWarningThread: false,
                id: conversationId,
              )).notifier,
            )
            .adminSendMessage(body: text, attachments: uploadedAttachmentUrls);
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

  @override
  Widget build(BuildContext context) {
    if (widget.selectedId == null) {
      return const Center(
        child: Text(
          'Select a conversation to start chatting',
          style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
        ),
      );
    }

    final activeState = ref.watch(adminActiveConversationProvider);
    if (activeState == null) {
      return const Center(child: Text("Select a conversation"));
    }
    final activeId = activeState.id;

    final AsyncValue<List<dynamic>> messagesAsync;

    if (widget.isWarningThread) {
      messagesAsync = ref.watch(
        adminWarningMessagesViewModelProvider((
          isWarningThread: true,
          id: activeId,
        )),
      );
    } else {
      messagesAsync = ref.watch(
        adminSupportTicketsViewModelProvider((
          isWarningThread: false,
          id: activeId,
        )),
      );
    }

    if (_recipientFuture == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return FutureBuilder<GetAdminReceipentInfoByConversationidResponse>(
      future: _recipientFuture,
      key: ValueKey(activeId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error loading recipient info: ${snapshot.error}'),
          );
        }

        final recipient = snapshot.data?.data;
        final name = recipient?.name ?? "User";
        final email = recipient?.email ?? "User Email";
        final avatarUrl = recipient?.avatarUrl ?? "";
        final bool isClosedStatus = recipient?.isClosed ?? false;
        final bool showInputFields = !isClosedStatus;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: AppColors.surface,
          ),
          child: Column(
            spacing: 15,
            children: [
              // ─── CONVERSATION HEADER ───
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
                  const Spacer(),
                  if (widget.isWarningThread && !isClosedStatus) ...[
                    PrimaryButton(
                      width: 200,
                      height: 40,
                      label: "Mark as close",
                      onPressed: () async {
                        try {
                          await ref
                              .read(adminConversationRepositoryProvider)
                              .closeWarningThread(
                                PostCloseWarningThreadRequestModel(
                                  id: activeId,
                                ),
                              );

                          // 1. Refresh the warning threads list
                          ref
                              .read(
                                paginatedAdminWarningThreadsProvider.notifier,
                              )
                              .refresh();

                          // 2. Re-fetch recipient info to update isClosed and trigger FutureBuilder rebuild
                          _fetchRecipientInfo(activeId);
                        } on DioException catch (e) {
                          String message =
                              e.response?.data['message'] ??
                              "Something went wrong";
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(message),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      },
                      prefixIcon: Icons.close,
                      color: AppColors.primary,
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  PrimaryButton(
                    width: 120,
                    height: 40,
                    label: "Export",
                    onPressed: () async {
                      try {
                        final repo = ref.read(
                          adminConversationRepositoryProvider,
                        );
                        Uint8List? fileBytes;
                        String fileName = '';

                        if (widget.isWarningThread) {
                          fileBytes = await repo.exportWarningThreadMessages(
                            GetWtMessageExportRequestModel(id: activeId),
                          );
                          fileName = 'warning_thread_$activeId.pdf';
                        } else {
                          fileBytes = await repo.exportSupportMessages(
                            GetSmMessageExportRequestModel(id: activeId),
                          );
                          fileName = 'support_ticket_$activeId.pdf';
                        }

                        if (fileBytes != null && fileBytes.isNotEmpty) {
                          final blob = html.Blob([
                            fileBytes,
                          ], 'application/pdf');
                          final url = html.Url.createObjectUrlFromBlob(blob);
                          final anchor = html.AnchorElement(href: url)
                            ..setAttribute("download", fileName)
                            ..click();
                          html.Url.revokeObjectUrl(url);
                        }
                      } on DioException catch (e) {
                        String message =
                            e.response?.data['message'] ??
                            "Something went wrong";
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(message),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(e.toString()),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    },
                    prefixIcon: Icons.download,
                    color: AppColors.primary,
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1,
                    ),
                  ),
                ],
              ),
              const Divider(height: 1, color: AppColors.divider),

              // ─── MESSAGE LIST ───
              Expanded(child: _buildMessageListSection(messagesAsync)),

              // ─── INPUT FIELD ───
              (showInputFields)
                  ? _buildMessageInputSection(activeId)
                  : const Center(
                      child: Text("This thread has been closed by admin"),
                    ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessageListSection(AsyncValue<List<dynamic>> messagesAsync) {
    return messagesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error loading messages: $err')),
      data: (messages) {
        if (messages.isEmpty) {
          return const Center(
            child: Text(
              'No Messages',
              style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppDimens.pageHPadding),
          reverse: true,
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final dynamic message = messages[index];
            final isMe = message.senderType == 'admin';

            return AdminMessageBubble(
              isMe: isMe,
              message: message.body,
              time:
                  "${message.createdAt.hour.toString().padLeft(2, '0')}:${message.createdAt.minute.toString().padLeft(2, '0')}",
              attachments: message.attachments,
            );
          },
        );
      },
    );
  }

  Widget _buildMessageInputSection(String activeId) {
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
              onRemove: (index) => setState(() {
                attachments.removeAt(index);
              }),
            ),
          ],
          Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.attach_file_rounded,
                  color: AppColors.textSecondary,
                  size: 24,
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
                      for (var file in result.files) {
                        if (!attachments.any(
                          (a) => a.name == file.name && a.size == file.size,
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
                  onSubmitted: (_) => _isSending ? null : _handleSend(activeId),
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
                builder: (context, value, child) {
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
