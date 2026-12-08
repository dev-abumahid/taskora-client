import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/become_provider_hero_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/provider_categories_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/provider_cta_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/provider_faq_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/provider_process_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/provider_offer_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/provider_testimonials_section.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/provider_why_join_section.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

/// Provider acquisition page matching Page 5 of Taskora Final Preview HTML
class BecomeProviderPage extends ConsumerStatefulWidget {
  const BecomeProviderPage({super.key});

  @override
  ConsumerState<BecomeProviderPage> createState() => _BecomeProviderPageState();
}

class _BecomeProviderPageState extends ConsumerState<BecomeProviderPage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _processKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToProcess() {
    final target = _processKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        alignment: 0.08,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    // Fetch dynamic referral/bonus program values from API
    final programsAsync = ref.watch(publicReferralProgramsProvider);
    final programsData =
        programsAsync.asData?.value ?? const PublicReferralProgramsData();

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
              controller: _scrollController,
              child: Column(
                children: [
                  BecomeProviderHeroSection(
                    onHowItWorksPressed: _scrollToProcess,
                    programsData: programsData,
                  ),
                  KeyedSubtree(
                    key: _processKey,
                    child: const ProviderProcessSection(),
                  ),
                  const ProviderWhyJoinSection(),
                  ProviderOfferSection(programsData: programsData),
                  const ProviderTestimonialsSection(),
                  const ProviderCategoriesSection(),
                  const ProviderFaqSection(),
                  ProviderCtaSection(programsData: programsData),
                  const WebFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
