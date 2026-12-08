import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/widgets/attachment_preview_item.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';

class MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final ValueNotifier<List<PlatformFile>> attachmentsNotifier;
  final VoidCallback onPickAttachments;
  final ValueNotifier<bool> isSendingNotifier;

  const MessageInput({
    super.key,
    required this.controller,
    required this.onSend,
    required this.attachmentsNotifier,
    required this.onPickAttachments,
    required this.isSendingNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.md,
        AppDimens.sm,
        AppDimens.md,
        34,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF0F0F0))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder<List<PlatformFile>>(
            valueListenable: attachmentsNotifier,
            builder: (context, attachments, child) {
              if (attachments.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: AppDimens.smMd),
                child: SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: attachments.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppDimens.smMd),
                    itemBuilder: (context, index) {
                      final file = attachments[index];
                      return AttachmentPreviewItem(
                        file: file,
                        onRemove: () {
                          final List<PlatformFile> current = List.from(
                            attachmentsNotifier.value,
                          );
                          current.removeAt(index);
                          attachmentsNotifier.value = current;
                        },
                      );
                    },
                  ),
                ),
              );
            },
          ),
          Row(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: isSendingNotifier,
                builder: (context, isSending, child) {
                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    ),
                    child: IconButton(
                      onPressed: isSending ? null : onPickAttachments,
                      icon: const Icon(Icons.add, color: Colors.white),
                      constraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 44,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  );
                },
              ),
              const SizedBox(width: AppDimens.smMd),
              Expanded(
                child: ValueListenableBuilder<bool>(
                  valueListenable: isSendingNotifier,
                  builder: (context, isSending, child) {
                    return PrimaryTextFormField(
                      controller: controller,
                      enable: !isSending,
                      onFiledSubmitted: (_) => isSending ? null : onSend(),
                      hint: "Your Message",
                      maxLines: 5,
                    );
                  },
                ),
              ),
              const SizedBox(width: AppDimens.smMd),
              ListenableBuilder(
                listenable: Listenable.merge([
                  controller,
                  attachmentsNotifier,
                  isSendingNotifier,
                ]),
                builder: (context, child) {
                  final isSending = isSendingNotifier.value;
                  final hasInput =
                      controller.text.trim().isNotEmpty ||
                      attachmentsNotifier.value.isNotEmpty;
                  final isActive = hasInput && !isSending;

                  return InkWell(
                    onTap: isActive ? onSend : null,
                    child: Container(
                      height: AppDimens.buttonHeight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.md,
                      ),
                      decoration: BoxDecoration(
                        color: hasInput
                            ? AppColors.primary
                            : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                      ),
                      alignment: Alignment.center,
                      child: Visibility(
                        visible: !isSending,
                        replacement: SizedBox(
                          width: AppDimens.iconSm,
                          height: AppDimens.iconSm,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: hasInput ? Colors.white : AppColors.primary,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              "Send",
                              style: TextStyle(
                                color: hasInput
                                    ? Colors.white
                                    : Colors.grey[600],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: AppDimens.sm),
                            Icon(
                              Icons.send_rounded,
                              color: hasInput
                                  ? Colors.white
                                  : AppColors.primary,
                              size: AppDimens.iconMd,
                            ),
                          ],
                        ),
                      ),
                    ),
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
