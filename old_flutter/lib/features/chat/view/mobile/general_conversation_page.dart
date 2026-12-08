import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mime/mime.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/get_receipent_info_by_conversationid/get_receipent_info_by_conversationid_response.dart';
import 'package:service_marketplace_au_frontend/features/chat/model/post_message/post_message_request.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/widgets/message_bubble.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/widgets/message_input.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/active_conversation_provider.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/conversation_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/message_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';

const _imageExtensions = ['jpg', 'jpeg', 'png', 'webp'];
const _docExtensions = ['pdf', 'doc', 'docx', 'txt'];

class GeneralConversationPage extends ConsumerStatefulWidget {
  final String conversationId;
  const GeneralConversationPage({super.key, required this.conversationId});

  @override
  ConsumerState<GeneralConversationPage> createState() =>
      _GeneralConversationPageState();
}

class _GeneralConversationPageState
    extends ConsumerState<GeneralConversationPage> {
  late final TextEditingController _messageController;
  final ScrollController _scrollController = ScrollController();
  final _attachmentsNotifier = ValueNotifier<List<PlatformFile>>([]);
  final _isSendingNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _scrollController.addListener(
      _onScroll,
    ); // Attach scroll listener for pagination

    Future.microtask(() {
      ref
          .read(activeConversationProvider.notifier)
          .setActive(widget.conversationId, category: ChatCategory.normal);
      ref
          .read(messagesViewModelProvider(widget.conversationId).notifier)
          .refresh();
      ref
          .read(conversationViewModelProvider.notifier)
          .switchConversation(widget.conversationId);
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref
          .read(messagesViewModelProvider(widget.conversationId).notifier)
          .fetchNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _messageController.dispose();
    _scrollController.dispose();
    _attachmentsNotifier.dispose();
    _isSendingNotifier.dispose();
    super.dispose();
  }

  Future<void> _onPickAttachments() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowMultiple: true,
      withData: true,
      allowedExtensions: [..._imageExtensions, ..._docExtensions],
    );
    if (result != null) {
      final List<PlatformFile> current = List.from(_attachmentsNotifier.value);
      for (var file in result.files) {
        if (!current.any((a) => a.name == file.name && a.size == file.size)) {
          current.add(file);
        }
      }
      _attachmentsNotifier.value = current;
    }
  }

  Future<void> _handleSend() async {
    final text = _messageController.text.trim();
    final currentAttachments = _attachmentsNotifier.value;
    if (text.isEmpty && currentAttachments.isEmpty) return;

    if (_isSendingNotifier.value) return;
    _isSendingNotifier.value = true;

    try {
      List<PostMessageAttachment>? uploadedAttachments;

      if (currentAttachments.isNotEmpty) {
        final helper = FileUploadHelper();
        final uploadResults = await helper.uploadRawFiles(
          files: currentAttachments
              .map((f) => (bytes: f.bytes!, fileName: f.name))
              .toList(),
          folder: StorageFolder.conversations,
        );

        uploadedAttachments = uploadResults
            .map(
              (r) => PostMessageAttachment(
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
          .read(messagesViewModelProvider(widget.conversationId).notifier)
          .sendMessage(message: text, attachments: uploadedAttachments);

      _messageController.clear();
      _attachmentsNotifier.value = [];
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
      _isSendingNotifier.value = false;
    }
  }

  String _formatDate(DateTime date) {
    // 1. Convert to local time if the API returns UTC
    final localDate = date.toLocal();

    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final day = days[localDate.weekday - 1];

    // 2. Correct 12-hour format calculation
    final hour = localDate.hour % 12 == 0 ? 12 : localDate.hour % 12;
    final minute = localDate.minute.toString().padLeft(2, '0');

    // 3. Fix AM/PM condition (>= 12 is PM)
    final period = localDate.hour >= 12 ? 'PM' : 'AM';

    return "$day $hour:$minute $period";
  }

  @override
  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(
      messagesViewModelProvider(widget.conversationId),
    );

    // Watch recipient info provider snapshot
    final recipientInfoAsync = ref.watch(
      recipientInfoProvider(widget.conversationId),
    );

    final currentUserId = ref
        .read(authViewmodelProvider)
        .value
        ?.authResponse
        ?.user
        .id;

    // Extract isDeleted safely from data layer
    final isDeleted = recipientInfoAsync.when(
      data: (info) => info?.data?.isDeleted ?? false,
      loading: () => false,
      error: (_, __) => false,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: SecondaryAppBar(
          title: recipientInfoAsync.when(
            data: (info) => info?.data?.name ?? "Chat",
            loading: () => "Loading...",
            error: (_, __) => "Chat",
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: messagesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
                data: (messages) {
                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.md,
                      vertical: AppDimens.mdLg,
                    ),
                    reverse: true,
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final isMe = message.senderId == currentUserId;

                      bool showDate = false;
                      if (index == messages.length - 1) {
                        showDate = true;
                      } else {
                        final prevMessage = messages[index + 1];
                        if (message.createdAt
                                .difference(prevMessage.createdAt)
                                .inMinutes >
                            30) {
                          showDate = true;
                        }
                      }

                      return Column(
                        children: [
                          if (showDate)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppDimens.mdLg,
                              ),
                              child: Text(
                                _formatDate(message.createdAt),
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: AppDimens.fontSmMd,
                                ),
                              ),
                            ),
                          MessageBubble(message: message, isMe: isMe),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            // Render input if account is active, otherwise render disabled notice banner
            if (!isDeleted)
              MessageInput(
                controller: _messageController,
                onSend: _handleSend,
                attachmentsNotifier: _attachmentsNotifier,
                onPickAttachments: _onPickAttachments,
                isSendingNotifier: _isSendingNotifier,
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimens.md),
                color: Colors.grey[200],
                child: const Text(
                  "This account has been deleted. You can no longer send messages.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppDimens.fontSmMd,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
