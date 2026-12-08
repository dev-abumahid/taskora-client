import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/blog/data/blog_repository.dart';
import 'package:service_marketplace_au_frontend/features/blog/view/blog_widgets.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/blog_card.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

const _articlesPerPage = 4;
const _blogCategories = {'': Icons.view_list_rounded, ...blogCategoryIcons};

class BlogPage extends ConsumerStatefulWidget {
  const BlogPage({super.key});

  @override
  ConsumerState<BlogPage> createState() => _BlogPageState();
}

class _BlogPageState extends ConsumerState<BlogPage> {
  int _page = 1;
  String _selectedCategory = '';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category.trim();
      _page = 1;
    });
  }

  void _onSearchSubmitted(String query) {
    setState(() {
      _searchQuery = query.trim();
      _page = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    final useDrawer = WebNavBar.prefersDrawer(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    final sidebar = Sidebar(
      currentLocation: currentLocation,
      items: AppConstants.guestSidebarItems,
      isMobileOrTablet: useDrawer,
      showUserInfo: false,
    );

    final provider = blogListProvider((
      page: _page,
      limit: _articlesPerPage,
      search: _searchQuery,
      category: _selectedCategory,
    ));
    final articles = ref.watch(provider);

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: useDrawer
          ? Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(),
              width: screenWidth,
              child: sidebar,
            )
          : null,
      body: SelectionArea(
        child: Column(
          children: [
            const WebNavBar(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _BlogHero(
                      isMobile: isMobile,
                      searchController: _searchController,
                      onSearch: _onSearchSubmitted,
                    ),
                    _BlogLatestArticlesSection(
                      isMobile: isMobile,
                      selectedCategory: _selectedCategory,
                      onCategorySelected: _onCategorySelected,
                      articles: articles,
                      onPage: (page) => setState(() => _page = page),
                      retry: () => ref.invalidate(provider),
                    ),
                    _BlogNewsletterSection(isMobile: isMobile),
                    const WebFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. HERO SECTION (#p-blog .hero)
// ─────────────────────────────────────────────────────────────────────────────
class _BlogHero extends StatelessWidget {
  final bool isMobile;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;

  const _BlogHero({
    required this.isMobile,
    required this.searchController,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final hpad = isMobile ? 20.0 : 48.0;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-1.0, -0.17),
          end: Alignment(1.0, 0.17),
          colors: [Color(0xFFF3F9FF), Color(0xFFE4F1FF)],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: hpad),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      _buildHeroImage(isMobile: true),
                      Padding(
                        padding: const EdgeInsets.only(top: 26, bottom: 32),
                        child: _buildHeroCopy(context, isMobile: true),
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 56),
                          child: _buildHeroCopy(context, isMobile: false),
                        ),
                      ),
                      const SizedBox(width: 24),
                      _buildHeroImage(isMobile: false),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCopy(BuildContext context, {required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pill Badge (.pillx)
        Container(
          padding: const EdgeInsets.fromLTRB(8, 7, 16, 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F0874F8), // rgba(8,116,248,.12)
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0874F8),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'TASKORA',
                  style: ReferralFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Blog',
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 13 : 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0874F8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Title h1
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: RichText(
            text: TextSpan(
              style: ReferralFonts.poppins(
                fontSize: isMobile ? 32 : 66,
                fontWeight: FontWeight.w700,
                height: 1.06,
                letterSpacing: isMobile ? -1 : -2,
                color: const Color(0xFF041256),
              ),
              children: [
                TextSpan(
                  text: isMobile
                      ? 'Tips, Guides & Ideas for '
                      : 'Tips, Guides & Ideas \nfor ',
                ),
                const TextSpan(
                  text: 'Everyday Tasks',
                  style: TextStyle(color: Color(0xFF0874F8)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Paragraph (.hc p)
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            'Helpful articles, how-to guides and marketplace tips to help you get more done with Taskora.',
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 15 : 18,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF30405F),
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Search Bar (.sb)
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            height: isMobile ? 54 : 60,
            padding: const EdgeInsets.fromLTRB(20, 5, 5, 5),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFCFDEED)),
              borderRadius: BorderRadius.circular(999),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1419466E), // rgba(25,70,110,.08)
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                const FaIcon(
                  FontAwesomeIcons.magnifyingGlass,
                  color: Color(0xFF60728D),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onSubmitted: onSearch,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      hintText: 'Search blog articles...',
                      hintStyle: TextStyle(
                        color: Color(0xFF8090A7),
                        fontSize: 16,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: true,
                      fillColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: ReferralFonts.roboto(
                      color: const Color(0xFF07134B),
                      fontSize: 16,
                    ),
                  ),
                ),
                _SearchButton(
                  isMobile: isMobile,
                  onTap: () => onSearch(searchController.text),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroImage({required bool isMobile}) {
    return SizedBox(
      width: isMobile ? double.infinity : 440,
      height: isMobile ? 250 : 380,
      child: Image.asset(
        'assets/images/Woman reading Taskora tips on her laptop.png',
        fit: BoxFit.contain,
        alignment: isMobile ? Alignment.bottomCenter : Alignment.bottomRight,
        errorBuilder: (context, error, stackTrace) => Image.asset(
          'assets/images/blog_hero.png',
          fit: BoxFit.contain,
          alignment: isMobile ? Alignment.bottomCenter : Alignment.bottomRight,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _SearchButton extends StatefulWidget {
  final bool isMobile;
  final VoidCallback onTap;

  const _SearchButton({required this.isMobile, required this.onTap});

  @override
  State<_SearchButton> createState() => _SearchButtonState();
}

class _SearchButtonState extends State<_SearchButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return SelectionContainer.disabled(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: widget.isMobile ? 44 : 50,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isMobile ? 20 : 32,
            ),
            decoration: BoxDecoration(
              color: _isHovered
                  ? const Color(0xFF065FCC)
                  : const Color(0xFF0874F8),
              borderRadius: BorderRadius.circular(999),
              boxShadow: _isHovered
                  ? const [
                      BoxShadow(
                        color: Color(0x400874F8),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                'Search',
                style: ReferralFonts.poppins(
                  fontSize: widget.isMobile ? 15 : 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. LATEST ARTICLES SECTION (#p-blog .la & .bgrid)
// ─────────────────────────────────────────────────────────────────────────────
class _BlogLatestArticlesSection extends StatelessWidget {
  final bool isMobile;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final AsyncValue<BlogResults> articles;
  final ValueChanged<int> onPage;
  final VoidCallback retry;

  const _BlogLatestArticlesSection({
    required this.isMobile,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.articles,
    required this.onPage,
    required this.retry,
  });

  List<String> get categories => {
    ..._blogCategories.keys,
    selectedCategory,
    ...?articles.value?.items.map((article) => article.category),
  }.toList();

  @override
  Widget build(BuildContext context) {
    final hpad = isMobile ? 20.0 : 48.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(hpad, isMobile ? 44 : 72, hpad, 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header (.lh)
              if (isMobile)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSectionHeader(isMobile: true),
                    const SizedBox(height: 16),
                    _buildFilterRow(isMobile: true),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionHeader(isMobile: false),
                    Flexible(child: _buildFilterRow(isMobile: false)),
                  ],
                ),
              const SizedBox(height: 32),
              _buildGrid(context),
              if (articles.asData case final data?)
                BlogPagination(data.value, onPage),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'FROM THE BLOG',
          style: ReferralFonts.poppins(
            fontSize: isMobile ? 13 : 15,
            fontWeight: FontWeight.w700,
            letterSpacing: isMobile ? 2.0 : 2.2,
            color: const Color(0xFF0874F8),
          ),
        ),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 28 : 38,
              fontWeight: FontWeight.w700,
              height: 1.15,
              letterSpacing: -0.5,
              color: const Color(0xFF041256),
            ),
            children: const [
              TextSpan(text: 'Latest '),
              TextSpan(
                text: 'Articles',
                style: TextStyle(color: Color(0xFF0874F8)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterRow({required bool isMobile}) {
    if (isMobile) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: [
            for (final cat in categories) ...[
              _FilterPillButton(
                label: cat.isEmpty ? 'All Articles' : cat,
                isSelected: selectedCategory.toLowerCase() == cat.toLowerCase(),
                isMobile: true,
                onTap: () => onCategorySelected(cat),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.end,
      children: [
        for (final cat in categories)
          _FilterPillButton(
            label: cat.isEmpty ? 'All Articles' : cat,
            isSelected: selectedCategory.toLowerCase() == cat.toLowerCase(),
            isMobile: false,
            onTap: () => onCategorySelected(cat),
          ),
      ],
    );
  }

  Widget _articleCard(BuildContext context, BlogArticle article) => BlogCard(
    article: article,
    onTap: () => context.push(RouteNames.blogArticle(article.id)),
  );

  Widget _buildGrid(BuildContext context) {
    final results = articles.when(
      skipLoadingOnRefresh: false,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => BlogLoadError(error, retry),
      data: (result) {
        if (result.items.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No matching articles.')),
          );
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            const gap = 20.0;
            final columns = isMobile
                ? 1
                : (constraints.maxWidth >= 790 ? 3 : 2);
            final width =
                (constraints.maxWidth - (columns - 1) * gap) / columns;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FeaturedArticleCard(
                  article: result.items.first,
                  isMobile: isMobile || constraints.maxWidth < 640,
                ),
                if (result.items.length > 1) ...[
                  const SizedBox(height: gap),
                  Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final article in result.items.skip(1))
                        SizedBox(
                          width: width,
                          child: _articleCard(context, article),
                        ),
                    ],
                  ),
                ],
              ],
            );
          },
        );
      },
    );
    final sidebar = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CategoriesSidebarCard(onCategorySelected: onCategorySelected),
        const SizedBox(height: 20),
        const _AppPromoSidebarCard(),
      ],
    );
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [results, const SizedBox(height: 20), sidebar],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: results),
        const SizedBox(width: 26),
        SizedBox(width: 330, child: sidebar),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FILTER PILL BUTTON (.flt button)
// ─────────────────────────────────────────────────────────────────────────────
class _FilterPillButton extends StatefulWidget {
  final String label;
  final bool isSelected;
  final bool isMobile;
  final VoidCallback onTap;

  const _FilterPillButton({
    required this.label,
    required this.isSelected,
    required this.isMobile,
    required this.onTap,
  });

  @override
  State<_FilterPillButton> createState() => _FilterPillButtonState();
}

class _FilterPillButtonState extends State<_FilterPillButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isSelected;

    return SelectionContainer.disabled(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.symmetric(
              horizontal: widget.isMobile ? 16 : 20,
              vertical: widget.isMobile ? 9 : 11,
            ),
            decoration: BoxDecoration(
              color: active ? const Color(0xFF0874F8) : Colors.white,
              border: Border.all(
                color: active
                    ? const Color(0xFF0874F8)
                    : (_isHovered
                          ? const Color(0xFF0874F8)
                          : const Color(0xFFCFDEED)),
              ),
              borderRadius: BorderRadius.circular(999),
              boxShadow: active
                  ? const [
                      BoxShadow(
                        color: Color(0x470874F8), // rgba(8,116,248,.28)
                        blurRadius: 14,
                        offset: Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              widget.label,
              style: ReferralFonts.poppins(
                fontSize: widget.isMobile ? 14 : 15,
                fontWeight: FontWeight.w700,
                color: active
                    ? Colors.white
                    : (_isHovered
                          ? const Color(0xFF0874F8)
                          : const Color(0xFF041256)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FEATURED ARTICLE CARD (.ft)
// ─────────────────────────────────────────────────────────────────────────────
class _FeaturedArticleCard extends StatefulWidget {
  final BlogArticle article;
  final bool isMobile;

  const _FeaturedArticleCard({required this.article, this.isMobile = false});

  @override
  State<_FeaturedArticleCard> createState() => _FeaturedArticleCardState();
}

class _FeaturedArticleCardState extends State<_FeaturedArticleCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    if (widget.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildImage(isMobile: true),
          const SizedBox(height: 16),
          _buildContent(isMobile: true),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 48, child: _buildImage(isMobile: false)),
        const SizedBox(width: 30),
        Expanded(flex: 52, child: _buildContent(isMobile: false)),
      ],
    );
  }

  Widget _buildImage({required bool isMobile}) {
    return Container(
      height: isMobile ? 220 : 340,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1419466E),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          BlogCover(widget.article.coverImage),
          Positioned(
            left: 16,
            top: 16,
            right: 16,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x24041256), // rgba(4,18,86,.14)
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  widget.article.category,
                  style: ReferralFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0874F8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent({required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Meta
        Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 17,
              color: Color(0xFF0874F8),
            ),
            const SizedBox(width: 8),
            Text(
              widget.article.metadata,
              style: ReferralFonts.roboto(
                fontSize: 14,
                color: const Color(0xFF52617C),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Heading h3
        Text(
          widget.article.title,
          style: ReferralFonts.poppins(
            fontSize: isMobile ? 24 : 32,
            fontWeight: FontWeight.w700,
            height: 1.2,
            letterSpacing: -0.5,
            color: const Color(0xFF041256),
          ),
        ),
        const SizedBox(height: 12),
        // Description p
        Text(
          widget.article.shortDesc,
          style: ReferralFonts.roboto(
            fontSize: isMobile ? 15 : 17,
            fontWeight: FontWeight.w400,
            height: 1.55,
            color: const Color(0xFF44526E),
          ),
        ),
        const SizedBox(height: 16),
        // Read More Button (.rm)
        SelectionContainer.disabled(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: GestureDetector(
              onTap: () =>
                  context.push(RouteNames.blogArticle(widget.article.id)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Read More',
                    style: ReferralFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0874F8),
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    transform: Matrix4.translationValues(
                      _isHovered ? 4 : 0,
                      0,
                      0,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: Color(0xFF0874F8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CATEGORIES SIDEBAR CARD (.catp)
// ─────────────────────────────────────────────────────────────────────────────
class _CategoriesSidebarCard extends ConsumerWidget {
  final ValueChanged<String> onCategorySelected;
  const _CategoriesSidebarCard({required this.onCategorySelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Material(
    color: const Color(0xFFEEF6FF),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: const BorderSide(color: Color(0xFFD5E7F8)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Categories',
            style: ReferralFonts.poppins(
              fontSize: 24,
              color: const Color(0xFF041256),
            ),
          ),
          const SizedBox(height: 8),
          for (final entry in _blogCategories.entries) ...[
            if (entry.key.isNotEmpty)
              const Divider(height: 1, thickness: 1, color: Color(0xFFD5E3F5)),
            _CategoryRow(
              icon: entry.value,
              title: entry.key.isEmpty ? 'All Articles' : entry.key,
              results: ref.watch(
                blogListProvider((
                  page: 1,
                  limit: _articlesPerPage,
                  search: '',
                  category: entry.key,
                )),
              ),
              onTap: () => onCategorySelected(entry.key),
            ),
          ],
        ],
      ),
    ),
  );
}

class _CategoryRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final AsyncValue<BlogResults> results;
  final VoidCallback onTap;

  const _CategoryRow({
    required this.icon,
    required this.title,
    required this.results,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final count = results.when(
      data: (page) => page.total.toString(),
      loading: () => '…',
      error: (_, _) => '—',
    );
    return SelectionContainer.disabled(
      child: TextButton(
        onPressed: onTap,
        style: ButtonStyle(
          alignment: Alignment.centerLeft,
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: 12),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused)
                ? const Color(0xFF0874F8)
                : const Color(0xFF041256),
          ),
          textStyle: WidgetStatePropertyAll(
            ReferralFonts.roboto(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF0874F8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 21, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: '$title ',
                  children: [
                    TextSpan(
                      text: '($count)',
                      style: const TextStyle(
                        color: Color(0xFF52617C),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppPromoSidebarCard extends StatelessWidget {
  const _AppPromoSidebarCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF063781), Color(0xFF0758CF)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x38063781), // rgba(6,55,129,.22)
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.fromLTRB(24, 28, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title h4
          RichText(
            text: TextSpan(
              style: ReferralFonts.poppins(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: Colors.white,
              ),
              children: const [
                TextSpan(text: 'Get More Done with the \n'),
                TextSpan(
                  text: 'Taskora App',
                  style: TextStyle(color: Color(0xFF8CCBFF)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Checkmarks
          const _CheckItem(text: 'Post & manage tasks'),
          const SizedBox(height: 11),
          const _CheckItem(text: 'Get real-time updates'),
          const SizedBox(height: 11),
          const _CheckItem(text: 'Message providers'),
          const SizedBox(height: 18),
          // App Store & Google Play row
          Row(
            children: [
              Expanded(
                child: _StoreMiniBadge(
                  icon: FontAwesomeIcons.apple,
                  smallText: 'Download on the',
                  storeName: 'App Store',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StoreMiniBadge(
                  icon: FontAwesomeIcons.googlePlay,
                  smallText: 'GET IT ON',
                  storeName: 'Google Play',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Phone mockup illustration
          SizedBox(
            width: double.infinity,
            height: 220,
            child: Image.asset(
              'assets/images/blog_app_phone.png',
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              errorBuilder: (context, error, stackTrace) => Image.asset(
                'assets/images/about_us_oage_mobile_view.png',
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckItem extends StatelessWidget {
  final String text;

  const _CheckItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF8CCBFF),
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: ReferralFonts.roboto(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: const Color(0xFFE3EEFF),
          ),
        ),
      ],
    );
  }
}

class _StoreMiniBadge extends StatefulWidget {
  final FaIconData icon;
  final String smallText;
  final String storeName;

  const _StoreMiniBadge({
    required this.icon,
    required this.smallText,
    required this.storeName,
  });

  @override
  State<_StoreMiniBadge> createState() => _StoreMiniBadgeState();
}

class _StoreMiniBadgeState extends State<_StoreMiniBadge> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return SelectionContainer.disabled(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: () {},
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: _isHovered ? 0.45 : 0.28),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withValues(alpha: _isHovered ? 0.6 : 0.25),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FaIcon(widget.icon, size: 20, color: Colors.white),
                const SizedBox(width: 6),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.smallText,
                        style: const TextStyle(
                          fontSize: 8,
                          color: Color(0xFFCFE3FB),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        widget.storeName,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. NEWSLETTER SECTION (#p-blog .subs)
// ─────────────────────────────────────────────────────────────────────────────
class _BlogNewsletterSection extends StatefulWidget {
  final bool isMobile;

  const _BlogNewsletterSection({required this.isMobile});

  @override
  State<_BlogNewsletterSection> createState() => _BlogNewsletterSectionState();
}

class _BlogNewsletterSectionState extends State<_BlogNewsletterSection> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onSubscribe() {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    _emailController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you for subscribing to Taskora Blog!'),
        backgroundColor: Color(0xFF0874F8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hpad = widget.isMobile ? 20.0 : 48.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        hpad,
        widget.isMobile ? 44 : 64,
        hpad,
        widget.isMobile ? 48 : 72,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: widget.isMobile ? 18 : 36,
              vertical: widget.isMobile ? 22 : 30,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF063781), Color(0xFF0758CF)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x38063781), // rgba(6,55,129,.22)
                  blurRadius: 28,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: widget.isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildNewsletterCopy(isMobile: true),
                      const SizedBox(height: 18),
                      _buildNewsletterForm(isMobile: true),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: _buildNewsletterCopy(isMobile: false)),
                      const SizedBox(width: 30),
                      _buildNewsletterForm(isMobile: false),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildNewsletterCopy({required bool isMobile}) {
    return Row(
      crossAxisAlignment: isMobile
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: Icon(
              Icons.mail_outline_rounded,
              color: Color(0xFF0874F8),
              size: 28,
            ),
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Stay Updated with Taskora',
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 22 : 26,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Get the latest tips, guides and platform updates straight to your inbox.',
                style: ReferralFonts.roboto(
                  fontSize: isMobile ? 15 : 16,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFD8E8FF),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNewsletterForm({required bool isMobile}) {
    return Container(
      width: isMobile ? double.infinity : 480,
      height: isMobile ? 54 : 58,
      padding: const EdgeInsets.fromLTRB(20, 5, 5, 5),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFCAD9E7)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          const Icon(Icons.email_outlined, color: Color(0xFF60728D), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _emailController,
              onSubmitted: (_) => _onSubscribe(),
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: 'Enter your email address',
                hintStyle: TextStyle(color: Color(0xFF757575), fontSize: 16),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: true,
                fillColor: Colors.transparent,
                hoverColor: Colors.transparent,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: ReferralFonts.roboto(
                color: const Color(0xFF07134A),
                fontSize: 16,
              ),
            ),
          ),
          _SubscribeButton(isMobile: isMobile, onTap: _onSubscribe),
        ],
      ),
    );
  }
}

class _SubscribeButton extends StatefulWidget {
  final bool isMobile;
  final VoidCallback onTap;

  const _SubscribeButton({required this.isMobile, required this.onTap});

  @override
  State<_SubscribeButton> createState() => _SubscribeButtonState();
}

class _SubscribeButtonState extends State<_SubscribeButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return SelectionContainer.disabled(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: widget.isMobile ? 44 : 48,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isMobile ? 20 : 30,
            ),
            decoration: BoxDecoration(
              color: _isHovered
                  ? const Color(0xFF065FCC)
                  : const Color(0xFF0874F8),
              borderRadius: BorderRadius.circular(999),
              boxShadow: _isHovered
                  ? const [
                      BoxShadow(
                        color: Color(0x400874F8),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                'Subscribe',
                style: ReferralFonts.poppins(
                  fontSize: widget.isMobile ? 15 : 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
