import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';
import 'referral_typography.dart';
import 'sections/referral_examples_section.dart';
import 'sections/referral_hero_section.dart';
import 'sections/referral_how_it_works_section.dart';
import 'sections/referral_rewards_section.dart';
import 'sections/referral_summary_section.dart';

class ReferralProgramPage extends ConsumerWidget {
  const ReferralProgramPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mobile = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    final programsAsync = ref.watch(publicReferralProgramsProvider);
    final programsData =
        programsAsync.asData?.value ?? const PublicReferralProgramsData();
    final seeker = programsData.seekerProgram;
    final provider = programsData.providerProgram;

    final mainSidebar = Sidebar(
      currentLocation: currentLocation,
      items: AppConstants.guestSidebarItems,
      isMobileOrTablet: mobile,
      actionItems: const [],
      showUserInfo: false,
    );

    final referralTheme = Theme.of(context).copyWith(
      scaffoldBackgroundColor: Colors.white,
      textTheme: Theme.of(context).textTheme.apply(
        fontFamily: 'Roboto',
        bodyColor: const Color(0xFF44526E),
        displayColor: const Color(0xFF041256),
      ),
    );

    return Theme(
      data: referralTheme,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: mobile
            ? AppBar(
                title: Text(
                  'Referral Program',
                  style: ReferralFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: const Color(0xFF041256),
                  ),
                ),
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF041256),
                elevation: 0,
              )
            : null,
        drawer: mobile
            ? Drawer(
                elevation: 0,
                shape: const RoundedRectangleBorder(),
                width: screenWidth,
                child: mainSidebar,
              )
            : null,
        body: Column(
          children: [
            if (!mobile) const WebNavBar(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ReferralHeroSection(seeker: seeker, provider: provider),
                    ReferralHowItWorksSection(
                      seeker: seeker,
                      provider: provider,
                    ),
                    ReferralRewardsSection(seeker: seeker, provider: provider),
                    ReferralExamplesSection(seeker: seeker, provider: provider),
                    ReferralSummarySection(seeker: seeker, provider: provider),
                    if (!mobile) const WebFooter(),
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
