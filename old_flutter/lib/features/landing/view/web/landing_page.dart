import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/blog_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/categories_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/freedom_to_choose_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/hero_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/post_task_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/recent_services_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/reviews_section.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

class LandingPage extends ConsumerStatefulWidget {
  const LandingPage({super.key});

  @override
  ConsumerState<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends ConsumerState<LandingPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final scrolled = _scrollController.offset > 10;
    if (scrolled != _isScrolled) {
      setState(() => _isScrolled = scrolled);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    final mainSidebar = Sidebar(
      currentLocation: currentLocation,
      items: AppConstants.guestSidebarItems,
      isMobileOrTablet: isMobileOrTablet,
      actionItems: const [],
      showUserInfo: false,
    );
    return Scaffold(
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
          // ── Scrollable page content ──────────────────────────────────────
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                // 1. Hero — nav bar space is reserved inside HeroSection
                const HeroSection(),

                // 2. Post task guide
                const PostTaskSection(),

                // 3. Recent Services
                const RecentServicesSection(),

                // 4. Popular Categories
                const CategoriesSection(),

                // 5. Customer Reviews
                const ReviewsSection(),

                // 6. Freedom to Choose
                const FreedomToChooseSection(),

                // 7. Blog Section
                const BlogSection(),

                // 8. Footer
                const WebFooter(),
              ],
            ),
          ),

          // ── Sticky nav bar overlaid on top ───────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: _isScrolled ? Colors.white : Colors.transparent,
                border: _isScrolled
                    ? Border(
                        bottom: BorderSide(color: AppColors.divider, width: 1),
                      )
                    : null,
                boxShadow: _isScrolled
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Builder(
                builder: (scaffoldContext) {
                  final isAuthenticated =
                      ref.watch(authViewmodelProvider).value?.isAuthenticated ==
                      true;

                  if (isAuthenticated) {
                    return LoggedInNavBar(
                      isTransparent: !_isScrolled,
                      role: NavBarRole.landing,
                      // FIX 1: Pass the correct context block here to handle drawer events safely
                      onMenuPressed: () =>
                          Scaffold.of(scaffoldContext).openDrawer(),
                    );
                  } else {
                    return WebNavBar(
                      isTransparent: !_isScrolled,
                      backgroundColor: Colors.transparent,
                      // FIX 2: Changed "context" to "scaffoldContext"
                      onMenuPressed: () =>
                          Scaffold.of(scaffoldContext).openDrawer(),
                    );
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}


