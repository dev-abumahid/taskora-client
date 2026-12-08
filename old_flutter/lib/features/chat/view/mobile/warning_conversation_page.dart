import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_admin_receipent_info_by_conversationid/get_admin_receipent_info_by_conversationid_response.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/view/widget/admin_message_bubble.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/widgets/message_input.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/active_conversation_provider.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/wt_message_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';

class WarningConversationPage extends ConsumerStatefulWidget {
  final String threadId;
  const WarningConversationPage({super.key, required this.threadId});

  @override
  ConsumerState<WarningConversationPage> createState() =>
      _WarningConversationPageState();
}

class _WarningConversationPageState
    extends ConsumerState<WarningConversationPage> {
  late final TextEditingController _messageController;
  final ScrollController _scrollController = ScrollController();
  final _attachmentsNotifier = ValueNotifier<List<PlatformFile>>([]);
  final _isSendingNotifier = ValueNotifier<bool>(false);
  late Future<GetAdminReceipentInfoByConversationidResponse>
  _recipientInfoFuture;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _scrollController.addListener(_onScroll);

    Future.microtask(() {
      ref
          .read(activeConversationProvider.notifier)
          .setActive(widget.threadId, category: ChatCategory.warningThread);
      ref
          .read(
            warningMessagesViewModelProvider((
              isWarningThread: true,
              id: widget.threadId,
            )).notifier,
          )
          .refresh();
    });

    _recipientInfoFuture = ref
        .read(
          warningMessagesViewModelProvider((
            isWarningThread: true,
            id: widget.threadId,
          )).notifier,
        )
        .getAdminReceipentInfoByConversationId();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref
          .read(
            warningMessagesViewModelProvider((
              isWarningThread: true,
              id: widget.threadId,
            )).notifier,
          )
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
      allowedExtensions: [
        'jpg',
        'jpeg',
        'png',
        'webp',
        'pdf',
        'doc',
        'docx',
        'txt',
      ],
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
      List<String>? uploadedUrls;

      if (currentAttachments.isNotEmpty) {
        final helper = FileUploadHelper();
        final uploadResults = await helper.uploadRawFiles(
          files: currentAttachments
              .map((f) => (bytes: f.bytes!, fileName: f.name))
              .toList(),
          folder: StorageFolder.warningThreads,
        );
        uploadedUrls = uploadResults.map((r) => r.blobUrl).toList();
      }

      await ref
          .read(
            warningMessagesViewModelProvider((
              isWarningThread: true,
              id: widget.threadId,
            )).notifier,
          )
          .sendMessage(body: text, attachments: uploadedUrls);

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

  String _formatTime(DateTime date) {
    // Convert UTC timestamp to local timezone
    final localDate = date.toLocal();

    // Correct 12-hour calculation
    final hour = localDate.hour % 12 == 0 ? 12 : localDate.hour % 12;
    final minute = localDate.minute.toString().padLeft(2, '0');

    // 12-23 hours evaluate to PM
    final period = localDate.hour >= 12 ? 'PM' : 'AM';

    return "$hour:$minute $period";
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(
      warningMessagesViewModelProvider((
        isWarningThread: true,
        id: widget.threadId,
      )),
    );

    return FutureBuilder<GetAdminReceipentInfoByConversationidResponse>(
      future: _recipientInfoFuture,
      builder: (context, snapshot) {
        final recipient = snapshot.data?.data;
        final name = recipient?.name ?? "Admin";
        final isClosed = recipient?.isClosed ?? false;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(70),
            child: SecondaryAppBar(title: name),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: messagesAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Error: $err')),
                    data: (messages) {
                      if (messages.isEmpty) {
                        return const Center(child: Text("No messages yet"));
                      }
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
                          // In mobile context, the user is 'user', messages from admin have 'admin' senderType
                          final isMe = message.senderType == 'user';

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
                              AdminMessageBubble(
                                isMe: isMe,
                                message: message.body,
                                time: _formatTime(message.createdAt),
                                attachments: message.attachments,
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
                if (isClosed)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppDimens.lg),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      border: Border(top: BorderSide(color: Colors.grey[300]!)),
                    ),
                    child: const Text(
                      "This thread has been closed by admin",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                else
                  MessageInput(
                    controller: _messageController,
                    onSend: _handleSend,
                    attachmentsNotifier: _attachmentsNotifier,
                    onPickAttachments: _onPickAttachments,
                    isSendingNotifier: _isSendingNotifier,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
