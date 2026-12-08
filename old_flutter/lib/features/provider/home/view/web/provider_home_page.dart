import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/categories_section.dart';
// import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/cta_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/recent_services_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/reviews_section.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/view/web/sections/provider_hero_section.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';

/// Home page shown to logged-in providers.
///
/// Sections:
///   1. Hero (with logged-in nav bar)
///   2. Popular Categories       ← common section
///   3. Currently Posted Tasks   ← common section (RecentServicesSection)
///   4. Customer Reviews         ← common section
///   5. CTA
///   6. Footer
class ProviderHomePage extends StatefulWidget {
  const ProviderHomePage({super.key});

  @override
  State<ProviderHomePage> createState() => _ProviderHomePageState();
}

class _ProviderHomePageState extends State<ProviderHomePage> {
  final _scrollController = ScrollController();
  final _isScrolledNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final scrolled = _scrollController.offset > 20;
    if (scrolled != _isScrolledNotifier.value) {
      _isScrolledNotifier.value = scrolled;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _isScrolledNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    final mainSidebar = Sidebar(
      currentLocation: currentLocation,
      items: AppConstants.providerSidebarItems,
      isMobileOrTablet: isMobileOrTablet,
    );

    return Scaffold(
      // Drawer is opened automatically by matching framework find keys below
      drawer: isMobileOrTablet
          ? Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(),
              width: screenWidth,
              child: mainSidebar,
            )
          : null,
      body: Stack(
        children: [
          // ── Scrollable content ─────────────────────────────────────────
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                // 1. Hero (nav bar placeholder inside)
                const ProviderHeroSection(),

                // 2. Popular Categories
                const CategoriesSection(),

                // 3. Currently Posted Tasks
                RecentServicesSection(
                  onViewAll: () => context.go(RouteNames.providerFeed),
                ),

                // 4. Customer Reviews
                const ReviewsSection(),

                // 5. CTA
                // CtaSection(
                //   primaryLabel: 'Explore Services',
                //   onPrimaryPressed: () => context.go(RouteNames.providerFeed),
                //   showSecondaryButton: false,
                // ),

                // 6. Footer
                const WebFooter(),
              ],
            ),
          ),

          // ── Sticky nav bar ─────────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<bool>(
              valueListenable: _isScrolledNotifier,
              builder: (context, isScrolled, child) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(
                        color:
                            isScrolled ? AppColors.divider : Colors.transparent,
                        width: 1,
                      ),
                    ),
                    boxShadow: isScrolled
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: child,
                );
              },
              child: Builder(
                builder: (scaffoldContext) {
                  return LoggedInNavBar(
                    isTransparent: false,
                    role: NavBarRole.provider,
                    onMenuPressed: () =>
                        Scaffold.of(scaffoldContext).openDrawer(),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
