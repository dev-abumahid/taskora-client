import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

import 'sections/about_built_for_everyone_section.dart';
import 'sections/about_cta_section.dart';
import 'sections/about_explore_section.dart';
import 'sections/about_hero_section.dart';
import 'sections/about_message_section.dart';
import 'sections/about_mission_section.dart';
import 'sections/about_stats_section.dart';
import 'sections/about_what_we_do_section.dart';
import 'sections/about_why_taskora_section.dart';

/// Page 3: About Us
/// Reconstructed to match Taskora Final Preview 7 Pages.html (#p-about)
class AboutUsPage extends ConsumerWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    final sidebar = Sidebar(
      currentLocation: currentLocation,
      items: AppConstants.guestSidebarItems,
      isMobileOrTablet: isMobile,
      showUserInfo: false,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: isMobile
          ? Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(),
              width: screenWidth,
              child: sidebar,
            )
          : null,
      body: Column(
        children: [
          const WebNavBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: const [
                  AboutHeroSection(),
                  AboutStatsSection(),
                  AboutMissionSection(),
                  AboutWhatWeDoSection(),
                  AboutBuiltForEveryoneSection(),
                  AboutMessageSection(),
                  AboutWhyTaskoraSection(),
                  AboutExploreSection(),
                  AboutCtaSection(),
                  WebFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
