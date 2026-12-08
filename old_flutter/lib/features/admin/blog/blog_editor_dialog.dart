import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/features/blog/data/blog_repository.dart';
import 'package:service_marketplace_au_frontend/features/blog/view/blog_content.dart';
import 'package:service_marketplace_au_frontend/features/blog/view/blog_widgets.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';

import 'blog_body_paste.dart';
import 'blog_clipboard.dart'
    if (dart.library.js_interop) 'blog_clipboard_web.dart'
    as clipboard;
import 'blog_panel.dart';

class BlogEditorDialog extends ConsumerWidget {
  final String? id;
  const BlogEditorDialog({super.key, this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articleId = id;
    final compact = MediaQuery.sizeOf(context).width < 640;
    return Dialog(
      insetPadding: compact
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(compact ? 0 : 18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        namesRoute: true,
        explicitChildNodes: true,
        label: articleId == null ? 'New article' : 'Edit article',
        child: SizedBox(
          width: compact ? double.infinity : 1140,
          height: compact ? double.infinity : 880,
          child: articleId == null
              ? const _Editor()
              : ref
                    .watch(blogDetailProvider(articleId))
                    .when(
                      data: (article) => _Editor(original: article),
                      loading: () => Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ),
                      ),
                      error: (error, _) => Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BlogLoadError(
                              error,
                              () =>
                                  ref.invalidate(blogDetailProvider(articleId)),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  final BlogDetail? original;
  const _Editor({this.original});
  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.original?.title);
  late final _summary = TextEditingController(text: widget.original?.shortDesc);
  late String _category = widget.original?.category ?? '';
  late final _minutes = TextEditingController(
    text: widget.original?.readingTime.toString(),
  );
  late final _cover = TextEditingController(text: widget.original?.coverImage);
  late String _previewUrl = _cover.text;
  final _coverFocus = FocusNode();
  final _bodyFocus = FocusNode();
  late final VoidCallback _stopListeningForPaste;
  late final _body = QuillController(
    document: blogDocument(widget.original?.description ?? ''),
    selection: const TextSelection.collapsed(offset: 0),
    config: QuillControllerConfig(
      // Quill 11 exposes its menu/toolbar paste hook through this experimental API.
      // ignore: experimental_member_use
      clipboardConfig: QuillClipboardConfig(onClipboardPaste: _pasteFromMenu),
    ),
  );
  late final Delta _initialDelta;
  PlatformFile? _pendingCover;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Snapshot before the user edits, including bodies originally stored as HTML.
    _initialDelta = _body.document.toDelta();
    _coverFocus.addListener(_refreshPreview);
    _stopListeningForPaste = clipboard.listenForBlogPaste(
      () => _bodyFocus.hasFocus && _canPaste,
      (data) => pasteBlogBody(_body, data),
    );
  }

  bool get _canPaste =>
      mounted && !_saving && ModalRoute.of(context)?.isCurrent == true;

  Future<bool> _pasteFromMenu() async {
    final focus = FocusManager.instance.primaryFocus;
    final selection = _body.selection;
    try {
      final data = await clipboard.readBlogClipboard();
      if (!_canPaste ||
          selection != _body.selection ||
          (focus != FocusManager.instance.primaryFocus &&
              !_bodyFocus.hasFocus)) {
        return true;
      }
      return pasteBlogBody(_body, data, handlePlainText: kIsWeb);
    } on PlatformException {
      if (!kIsWeb) return false;
      if (_canPaste) {
        setState(
          () => _error =
              'Use Ctrl+V or ⌘V to paste directly into the article body.',
        );
      }
      return true;
    }
  }

  @override
  void dispose() {
    _stopListeningForPaste();
    _bodyFocus.dispose();
    _coverFocus.dispose();
    for (final controller in [_title, _summary, _minutes, _cover]) {
      controller.dispose();
    }
    _body.dispose();
    super.dispose();
  }

  void _refreshPreview() {
    if (_coverFocus.hasFocus || !mounted) return;
    final url = _cover.text.trim();
    final preview = _coverError(url) == null ? url : '';
    if (preview != _previewUrl) setState(() => _previewUrl = preview);
  }

  String? _coverError(String? value) {
    final uri = Uri.tryParse((value ?? '').trim());
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      return 'Choose an image or enter a public image URL';
    }
    if (uri.host.endsWith('.blob.core.windows.net') &&
        uri.queryParameters.containsKey('sig') &&
        value != widget.original?.coverImage) {
      return 'Use the permanent public image URL or choose a file.';
    }
    return null;
  }

  Future<void> _pickCover() async {
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: AppConstants.allowedImageExtensions,
        withData: true,
      );
      if (!mounted || picked == null || picked.files.isEmpty) return;
      final file = picked.files.first;
      if (file.bytes == null || file.bytes!.isEmpty) {
        setState(() => _error = 'This image could not be read.');
        return;
      }
      setState(() {
        _pendingCover = file;
        _error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not open the selected image.');
      }
    }
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Required' : null;

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final field = invalid.first;
        if (field.mounted) {
          Scrollable.ensureVisible(field.context, alignment: 0.2);
        }
      });
      return;
    }
    if (_body.document.toPlainText().trim().isEmpty) {
      setState(() => _error = 'Write the article body before publishing.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final delta = _body.document.toDelta();
      final description = widget.original != null && delta == _initialDelta
          ? widget.original!.description
          : blogDeltaToMarkdown(delta).trimRight();
      final pending = _pendingCover;
      if (pending != null) {
        // The storage API accepts this public folder for admin-managed covers.
        final uploaded = await FileUploadHelper().uploadRawFiles(
          folder: StorageFolder.categories,
          files: [(bytes: pending.bytes!, fileName: pending.name)],
        );
        if (!mounted) return;
        if (uploaded.isEmpty || uploaded.first.blobUrl.isEmpty) {
          setState(() => _error = 'Cover upload failed. Please try again.');
          return;
        }
        // Keep the permanent URL so retrying the article save reuses this upload.
        _cover.text = uploaded.first.blobUrl;
        _previewUrl = _cover.text;
        _pendingCover = null;
      }
      await ref.read(blogRepositoryProvider).save({
        'title': _title.text.trim(),
        'shortDesc': _summary.text.trim(),
        'readingTime': int.parse(_minutes.text.trim()),
        'category': _category,
        'coverImage': _cover.text.trim(),
        'description': description,
      }, original: widget.original);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = blogError(
            e,
            'Could not save this article. Please try again.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 640;
    final inset = compact ? 16.0 : 24.0;
    return PopScope(
      canPop: !_saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ExcludeFocus(
              excluding: _saving,
              child: AbsorbPointer(
                absorbing: _saving,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(inset),
                  child: Form(
                    key: _form,
                    child: LayoutBuilder(
                      builder: (context, bounds) {
                        final split = bounds.maxWidth >= 820;
                        const gap = 18.0;
                        final settingsWidth = split
                            ? (bounds.maxWidth * .30)
                                  .clamp(266.0, 320.0)
                                  .toDouble()
                            : bounds.maxWidth;
                        final writingWidth = split
                            ? bounds.maxWidth - settingsWidth - gap
                            : bounds.maxWidth;
                        final sideBySideSettings =
                            !split && settingsWidth >= 580;
                        final cardWidth = sideBySideSettings
                            ? (settingsWidth - gap) / 2
                            : settingsWidth;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            SizedBox(
                              width: writingWidth,
                              child: _writingPanel(compact),
                            ),
                            SizedBox(
                              width: settingsWidth,
                              child: Wrap(
                                spacing: gap,
                                runSpacing: gap,
                                children: [
                                  SizedBox(
                                    width: cardWidth,
                                    child: _coverPanel(),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: _settingsPanel(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_error != null)
            ColoredBox(
              color: const Color(0xFFFFF3F2),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 72),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: inset, vertical: 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Color(0xFFA92222)),
                    ),
                  ),
                ),
              ),
            ),
          const Divider(height: 1),
          ColoredBox(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: inset, vertical: 12),
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 6,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  BlogPrimaryAction(
                    icon: Icons.check_rounded,
                    label: _saving
                        ? 'Saving…'
                        : widget.original == null
                        ? 'Publish article'
                        : 'Save changes',
                    onPressed: _saving ? null : _save,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _writingPanel(bool compact) => BlogPanel(
    child: Padding(
      padding: EdgeInsets.all(compact ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(
            'Title',
            _title,
            hint: 'Article title',
            maxLength: 255,
            minLines: 1,
            lines: 3,
            keyboard: TextInputType.text,
            formatters: [FilteringTextInputFormatter.singleLineFormatter],
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          _field(
            'Short description',
            _summary,
            hint: 'Summary shown on article cards',
            lines: 2,
          ),
          const SizedBox(height: 20),
          const _FieldLabel('Article body'),
          const SizedBox(height: 7),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.cardBorder),
              borderRadius: BorderRadius.circular(9),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: const Color(0xFFF6F8FB),
                  child: QuillSimpleToolbar(
                    controller: _body,
                    config: const QuillSimpleToolbarConfig(
                      multiRowsDisplay: false,
                      color: Color(0xFFF6F8FB),
                      showFontFamily: false,
                      showFontSize: false,
                      showUnderLineButton: false,
                      showColorButton: false,
                      showBackgroundColorButton: false,
                      showSuperscript: false,
                      showSubscript: false,
                      showSearchButton: false,
                    ),
                  ),
                ),
                const Divider(height: 1),
                QuillEditor.basic(
                  controller: _body,
                  focusNode: _bodyFocus,
                  config: QuillEditorConfig(
                    // Let the browser deliver rich MIME data with the paste event.
                    customShortcuts: kIsWeb
                        ? const {
                            SingleActivator(
                              LogicalKeyboardKey.keyV,
                              control: true,
                            ): DoNothingAndStopPropagationTextIntent(),
                            SingleActivator(
                              LogicalKeyboardKey.keyV,
                              meta: true,
                            ): DoNothingAndStopPropagationTextIntent(),
                            SingleActivator(
                              LogicalKeyboardKey.insert,
                              shift: true,
                            ): DoNothingAndStopPropagationTextIntent(),
                          }
                        : null,
                    minHeight: compact ? 180 : 280,
                    customStyles: _writingStyles(compact),
                    scrollable: false,
                    padding: const EdgeInsets.all(16),
                    unknownEmbedBuilder: const BlogEmbedBuilder(),
                    placeholder: 'Write or paste your article…',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  DefaultStyles _writingStyles(bool compact) {
    final body = Theme.of(context).textTheme.bodyLarge!.copyWith(
      fontSize: 16,
      height: 1.55,
      color: AppColors.textPrimary,
    );
    DefaultTextBlockStyle block(TextStyle style, double before, double after) =>
        DefaultTextBlockStyle(
          style,
          HorizontalSpacing.zero,
          VerticalSpacing(before, after),
          VerticalSpacing.zero,
          null,
        );
    DefaultTextBlockStyle heading(double size) => block(
      body.copyWith(
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.4,
      ),
      12,
      6,
    );
    return DefaultStyles(
      paragraph: block(body, 0, 6),
      h1: heading(compact ? 23 : 26),
      h2: heading(compact ? 20 : 22),
      h3: heading(18),
    );
  }

  Widget _settingsPanel() => BlogPanel(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _PanelHeading('Publishing details'),
          const SizedBox(height: 16),
          const ExcludeSemantics(child: _FieldLabel('Category')),
          const SizedBox(height: 7),
          Semantics(
            label: 'Category',
            child: DropdownButtonFormField<String>(
              key: const ValueKey('blog-field-Category'),
              initialValue: blogCategoryIcons.containsKey(_category)
                  ? _category
                  : null,
              isExpanded: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: _fieldDecoration(),
              hint: Text(
                _category.trim().isEmpty ? 'Select a category' : _category,
                overflow: TextOverflow.ellipsis,
              ),
              items: [
                for (final name in blogCategoryIcons.keys)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
              onChanged: (value) => setState(() => _category = value ?? ''),
              validator: (value) => (value ?? _category).trim().isEmpty
                  ? 'Select a category'
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          _field(
            'Minutes to read',
            _minutes,
            hint: '5',
            keyboard: TextInputType.number,
            validator: (v) => (int.tryParse((v ?? '').trim()) ?? 0) > 0
                ? null
                : 'Enter a positive integer',
          ),
        ],
      ),
    ),
  );

  Widget _coverPanel() {
    final pending = _pendingCover;
    final hasCover = pending != null || _previewUrl.isNotEmpty;
    return BlogPanel(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _PanelHeading('Cover image'),
            const SizedBox(height: 6),
            const Text(
              'Choose a 1600 × 1000 px landscape image. Keep the subject near '
              'the centre so it stays in view when the blog card and article '
              'header crop the edges.',
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            if (hasCover) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(
                  aspectRatio: 1.6,
                  child: pending != null
                      ? Image.memory(
                          pending.bytes!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Center(
                            child: Text('Image preview unavailable'),
                          ),
                        )
                      : BlogCover(_previewUrl),
                ),
              ),
              Wrap(
                spacing: 4,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _pickCover,
                    icon: const Icon(Icons.image_outlined, size: 16),
                    label: const Text('Change image'),
                  ),
                  if (pending != null)
                    TextButton(
                      onPressed: () => setState(() => _pendingCover = null),
                      child: const Text('Undo'),
                    ),
                ],
              ),
              if (pending != null)
                Text(
                  pending.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
            ] else
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  backgroundColor: const Color(0xFFF5F8FE),
                  side: const BorderSide(color: Color(0xFFCFDDF3)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                onPressed: _pickCover,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 28,
                      color: AppColors.primary,
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Choose image',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            if (pending == null) ...[
              const SizedBox(height: 12),
              _field(
                'Cover image URL',
                _cover,
                hint: 'https://',
                keyboard: TextInputType.url,
                focusNode: _coverFocus,
                validator: _coverError,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    required String hint,
    int? maxLength,
    int lines = 1,
    int? minLines,
    List<TextInputFormatter>? formatters,
    TextStyle? style,
    TextInputType? keyboard,
    FocusNode? focusNode,
    FormFieldValidator<String>? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: _FieldLabel(label)),
        const SizedBox(height: 7),
        Semantics(
          label: label,
          child: TextFormField(
            key: ValueKey('blog-field-$label'),
            controller: controller,
            focusNode: focusNode,
            keyboardType: keyboard,
            textInputAction: keyboard == TextInputType.text
                ? TextInputAction.next
                : null,
            inputFormatters: formatters,
            minLines: minLines,
            maxLength: maxLength,
            maxLines: lines,
            validator: validator ?? _required,
            style: style,
            decoration: _fieldDecoration(hint),
          ),
        ),
      ],
    );
  }

  InputDecoration _fieldDecoration([String? hint]) => InputDecoration(
    hintText: hint,
    counterText: '',
    isDense: true,
    filled: true,
    fillColor: Colors.white,
    errorMaxLines: 3,
    hintStyle: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.cardBorder),
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
  );
}

class _PanelHeading extends StatelessWidget {
  final String text;
  const _PanelHeading(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
  );
}
