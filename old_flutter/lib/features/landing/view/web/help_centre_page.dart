import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/help_center_content.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

// ─── Page ─────────────────────────────────────────────────────────────────────

class HelpCentrePage extends StatelessWidget {
  const HelpCentrePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    final mainSidebar = Sidebar(
      currentLocation: currentLocation,
      items: AppConstants.guestSidebarItems,
      isMobileOrTablet: isMobileOrTablet,
      showUserInfo: false,
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isMobileOrTablet
          ? Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(),
              width: screenWidth,
              child: mainSidebar,
            )
          : null,
      body: Column(
        children: [
          const WebNavBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [HelpCenterContent(), const WebFooter()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
