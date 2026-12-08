import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/categories_section.dart';
// import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/cta_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/reviews_section.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/view/web/sections/popular_providers_section.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/view/web/sections/seeker_hero_section.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';

class SeekerHomePage extends StatefulWidget {
  const SeekerHomePage({super.key});

  @override
  State<SeekerHomePage> createState() => _SeekerHomePageState();
}

class _SeekerHomePageState extends State<SeekerHomePage> {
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

    // Build the configuration profile inside build step where parameters are live
    final mainSidebar = Sidebar(
      currentLocation: currentLocation,
      items: [
        SidebarItem(
          'Request a Service',
          "assets/icons/ros_icon.svg",
          RouteNames.postTask,
        ),
        ...AppConstants.seekerSidebarItems,
      ], // Statically explicitly assigned for the Seeker Home Page View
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
                // 1. Hero
                const SeekerHeroSection(),

                // 4. Popular Providers
                const PopularProvidersSection(),

                // Popular Categories
                const CategoriesSection(),

                // 5. Customer Reviews
                const ReviewsSection(),

                // 6. CTA
                // CtaSection(
                //   onPrimaryPressed: () => context.go(RouteNames.postTask),
                //   showSecondaryButton: false,
                // ),

                // 7. Footer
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
              // Use a Builder here to provide a context that is UNDER the Scaffold
              child: Builder(
                builder: (scaffoldContext) {
                  return LoggedInNavBar(
                    isTransparent: false,
                    role: NavBarRole.seeker,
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
