import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/blog/data/blog_repository.dart';
import 'package:service_marketplace_au_frontend/features/blog/view/blog_widgets.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/blog_card.dart';

class BlogSection extends ConsumerWidget {
  const BlogSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = blogListProvider((
      page: 1,
      limit: 3,
      category: '',
      search: '',
    ));
    final result = ref.watch(provider);
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return Container(
      color: const Color(0xFFF2F7FF),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppDimens.md : AppDimens.pageHPadding,
        vertical: isMobile ? AppDimens.xl2 : AppDimens.sectionSpacing,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(child: _BlogHeading()),
                  if (!isMobile) ...[
                    const SizedBox(width: AppDimens.md),
                    _VisitBlogButton(onTap: _openBlog),
                  ],
                ],
              ),
              const SizedBox(height: AppDimens.xl2),
              result.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) =>
                    BlogLoadError(e, () => ref.invalidate(provider)),
                data: (page) {
                  if (page.items.isEmpty) {
                    return const Text('No articles published yet.');
                  }
                  final cards = [
                    for (final article in page.items)
                      BlogCard(
                        article: article,
                        onTap: () =>
                            context.push(RouteNames.blogArticle(article.id)),
                      ),
                  ];
                  return isMobile
                      ? Column(spacing: AppDimens.md, children: cards)
                      : Row(
                          spacing: AppDimens.md,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final card in cards) Expanded(child: card),
                          ],
                        );
                },
              ),
              if (isMobile) ...[
                const SizedBox(height: AppDimens.md),
                _VisitBlogButton(onTap: _openBlog),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static void _openBlog(BuildContext context) {
    context.go(RouteNames.blog);
  }
}

class _BlogHeading extends StatelessWidget {
  const _BlogHeading();

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'OUR LATEST BLOG',
          style: ReferralFonts.poppins(
            color: const Color(0xFF0874F8),
            fontSize: isMobile ? 13 : 15,
            fontWeight: FontWeight.w800,
            letterSpacing: isMobile ? 2.0 : 2.2,
          ),
        ),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: ReferralFonts.poppins(
              color: const Color(0xFF07134A),
              fontSize: isMobile ? 28 : 38,
              fontWeight: FontWeight.w700,
              height: 1.15,
              letterSpacing: -0.5,
            ),
            children: const [
              TextSpan(
                text: 'Tips, Stories',
                style: TextStyle(color: Color(0xFF025FE0)),
              ),
              TextSpan(text: ' and More'),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Helpful guides, success stories and updates to help you get the most out of Taskora.',
          style: ReferralFonts.roboto(
            color: const Color(0xFF66728A),
            fontSize: isMobile ? 15 : 17,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _VisitBlogButton extends StatelessWidget {
  final void Function(BuildContext) onTap;

  const _VisitBlogButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => onTap(context),
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.arrow_forward, size: 18),
      label: const Text('Visit our blog'),
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: const Color(0xFF0874F8),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        minimumSize: const Size(144, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        textStyle: ReferralFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
