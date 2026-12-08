import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

import '../data/blog_repository.dart';
import 'blog_content.dart';
import 'blog_widgets.dart';

class BlogArticlePage extends ConsumerWidget {
  final String id;
  const BlogArticlePage({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = blogDetailProvider(id);
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: WebNavBar.prefersDrawer(context)
          ? Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(),
              width: MediaQuery.sizeOf(context).width,
              child: Sidebar(
                currentLocation: GoRouterState.of(context).uri.path,
                items: AppConstants.guestSidebarItems,
                isMobileOrTablet: true,
                showUserInfo: false,
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            const WebNavBar(),
            Expanded(
              child: CustomScrollView(
                key: PageStorageKey(id),
                slivers: [
                  const SliverToBoxAdapter(child: _BackToBlogs()),
                  ref
                      .watch(provider)
                      .when(
                        loading: () => const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (error, _) => SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    blogError(
                                      error,
                                      'This article could not be loaded.',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: ReferralFonts.roboto(fontSize: 17),
                                  ),
                                  TextButton(
                                    onPressed: () => ref.invalidate(provider),
                                    child: Text(
                                      'Retry',
                                      style: ReferralFonts.poppins(
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        data: (article) => SliverToBoxAdapter(
                          child: Column(
                            children: [
                              _ArticleHeader(article: article),
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  22,
                                  MediaQuery.sizeOf(context).width < 640
                                      ? 30
                                      : 48,
                                  22,
                                  64,
                                ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 704,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _ArticleBody(
                                        key: ValueKey(article.description),
                                        body: article.description,
                                      ),
                                      const SizedBox(height: 34),
                                      const Divider(
                                        height: 1,
                                        color: Color(0xFFDDE6F1),
                                      ),
                                      const SizedBox(height: 12),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: TextButton.icon(
                                          onPressed: () =>
                                              context.go(RouteNames.blog),
                                          icon: const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 18,
                                          ),
                                          iconAlignment: IconAlignment.end,
                                          label: Text(
                                            'All articles',
                                            style: ReferralFonts.poppins(
                                              fontSize: 14,
                                              color: const Color(0xFF025FE0),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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

class _BackToBlogs extends StatelessWidget {
  const _BackToBlogs();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: width < 640 ? 22 : 40,
        vertical: 8,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width >= 880 ? 1120 : 704),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => context.go(RouteNames.blog),
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Back to blogs'),
              style: ButtonStyle(
                foregroundColor: WidgetStateProperty.resolveWith(
                  (states) =>
                      states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.focused)
                      ? const Color(0xFF025FE0)
                      : const Color(0xFF52647C),
                ),
                padding: const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 6),
                ),
                textStyle: WidgetStatePropertyAll(
                  ReferralFonts.roboto(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArticleHeader extends StatelessWidget {
  final BlogDetail article;
  const _ArticleHeader({required this.article});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFF7FAFF), Color(0xFFEBF3FD)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      border: Border(bottom: BorderSide(color: Color(0xFFDDE6F1))),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 880;
        final phone = constraints.maxWidth < 640;
        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 26, height: 3, color: const Color(0xFF0874F8)),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    article.category.toUpperCase(),
                    style: ReferralFonts.poppins(
                      fontSize: 12,
                      letterSpacing: 1.5,
                      color: const Color(0xFF1557A9),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: phone ? 12 : 16),
            Semantics(
              header: true,
              child: SelectableText(
                article.title,
                style: ReferralFonts.poppins(
                  fontSize: phone
                      ? 33
                      : constraints.maxWidth < 1100
                      ? 42
                      : 50,
                  height: 1.12,
                  letterSpacing: phone ? -1.0 : -1.7,
                ),
              ),
            ),
            const SizedBox(height: 14),
            SelectableText(
              article.shortDesc,
              style: ReferralFonts.roboto(
                fontSize: phone ? 18 : 20,
                height: 1.5,
              ),
            ),
            SizedBox(height: phone ? 18 : 24),
            Text(
              article.metadata,
              style: ReferralFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF52647C),
              ),
            ),
          ],
        );
        final cover = ClipRRect(
          borderRadius: BorderRadius.circular(phone ? 12 : 18),
          child: AspectRatio(
            aspectRatio: wide ? 1.55 : 1.95,
            child: BlogCover(article.coverImage),
          ),
        );
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: phone ? 22 : 40,
            vertical: phone ? 26 : 44,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: wide ? 1120 : 704),
              child: wide
                  ? Row(
                      children: [
                        Expanded(flex: 11, child: copy),
                        const SizedBox(width: 48),
                        Expanded(flex: 10, child: cover),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [copy, const SizedBox(height: 24), cover],
                    ),
            ),
          ),
        );
      },
    ),
  );
}

class _ArticleBody extends StatefulWidget {
  final String body;
  const _ArticleBody({super.key, required this.body});
  @override
  State<_ArticleBody> createState() => _ArticleBodyState();
}

class _ArticleBodyState extends State<_ArticleBody> {
  late final QuillController controller;

  @override
  void initState() {
    super.initState();
    final document = blogDocument(widget.body);
    // Pasted HTML can specify its own face. Let the reader's heading and
    // paragraph styles supply the font while retaining emphasis and links.
    if (document.toDelta().operations.any(
      (op) => op.attributes?.containsKey('font') == true,
    )) {
      document.format(
        0,
        document.length - 1,
        Attribute.clone(Attribute.font, null),
      );
    }
    controller = QuillController(
      document: document,
      readOnly: true,
      selection: const TextSelection.collapsed(offset: 0),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < 640;
    final prose = ReferralFonts.roboto(
      fontSize: phone ? 17 : 18,
      height: 1.65,
      color: const Color(0xFF29394E),
    );
    final paragraph = DefaultTextBlockStyle(
      prose,
      HorizontalSpacing.zero,
      const VerticalSpacing(0, 8),
      VerticalSpacing.zero,
      null,
    );
    DefaultTextBlockStyle heading(double size) => DefaultTextBlockStyle(
      ReferralFonts.poppins(fontSize: size, height: 1.28, letterSpacing: -0.5),
      HorizontalSpacing.zero,
      const VerticalSpacing(20, 8),
      VerticalSpacing.zero,
      null,
    );
    final code = ReferralFonts.roboto(
      fontSize: phone ? 15 : 16,
      height: 1.55,
      color: const Color(0xFF234E80),
    );
    return QuillEditor.basic(
      controller: controller,
      config: QuillEditorConfig(
        scrollable: false,
        showCursor: false,
        unknownEmbedBuilder: const BlogEmbedBuilder(),
        customStyles: DefaultStyles(
          paragraph: paragraph,
          align: paragraph,
          indent: paragraph,
          leading: paragraph,
          h1: heading(phone ? 26 : 33),
          h2: heading(phone ? 23 : 27),
          h3: heading(phone ? 20 : 23),
          h4: heading(19),
          h5: heading(18),
          h6: heading(17),
          lists: DefaultListBlockStyle(
            prose,
            HorizontalSpacing.zero,
            const VerticalSpacing(4, 12),
            const VerticalSpacing(0, 4),
            null,
            null,
          ),
          quote: paragraph.copyWith(
            style: prose.copyWith(fontStyle: FontStyle.italic),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: Color(0xFF0874F8), width: 3),
              ),
            ),
          ),
          link: const TextStyle(
            color: Color(0xFF025FC8),
            decoration: TextDecoration.underline,
          ),
          code: paragraph.copyWith(
            style: code,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F5FB),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          inlineCode: InlineCodeStyle(
            style: code,
            backgroundColor: const Color(0xFFEAF1FA),
            radius: const Radius.circular(4),
          ),
        ),
      ),
    );
  }
}
