import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/app_promo_banner.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

/// Calculates the exact horizontal padding (--fpad) matching HTML:
/// #p-faq { --fpad: calc(var(--hpad) + 90px) } => 48px + 90px = 138px on desktop
/// #p-faq { --fpad: var(--hpad) } => 20px on mobile
double _getFpad(BuildContext context, bool isMobile) {
  if (isMobile) return 20.0;
  final screenWidth = MediaQuery.sizeOf(context).width;
  if (screenWidth >= 1200) {
    return 138.0;
  }
  return 48.0 + (screenWidth - 912.0) * (90.0 / (1200.0 - 912.0));
}

/// Page 4: FAQ Page
/// Reconstructed to match Taskora Final Preview 7 Pages.html (#p-faq)
class FaqPage extends ConsumerWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const isMobileApp = !kIsWeb;
    final isMobile = isMobileApp || LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;
    final fpad = _getFpad(context, isMobile);

    // On native mobile app (!kIsWeb): show mobile AppBar + Hero + FAQ list only.
    // On Web (both desktop and mobile web browsers): keep full web experience.
    if (isMobileApp) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FBFF),
        appBar: const SecondaryAppBar(title: 'FAQ'),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _FaqHero(isMobile: true, fpad: fpad, isMobileApp: true),
                _FaqAccordionSection(isMobile: true, fpad: fpad),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      );
    }

    // Fetch dynamic public referral programs for rewards (web only)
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
      backgroundColor: const Color(0xFFF8FBFF),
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
                children: [
                  _FaqHero(isMobile: isMobile, fpad: fpad),
                  _FaqAccordionSection(isMobile: isMobile, fpad: fpad),
                  _FaqExploreSection(
                    isMobile: isMobile,
                    fpad: fpad,
                    programsData: programsData,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: fpad),
                    child: const AppPromoBanner(),
                  ),
                  SizedBox(height: isMobile ? 32 : 64),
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

/// Hero Section for FAQ (#p-faq .hero)
class _FaqHero extends StatelessWidget {
  final bool isMobile;
  final double fpad;
  final bool isMobileApp;

  const _FaqHero({
    required this.isMobile,
    required this.fpad,
    this.isMobileApp = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-1.0, -0.17),
          end: Alignment(1.0, 0.17),
          colors: [Color(0xFFF3F9FF), Color(0xFFE4F1FF)],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Background decorative circle (620x620, rgba(190,222,255,.55))
          Positioned(
            right: isMobile ? -60 : -90,
            bottom: isMobile ? -140 : -260,
            width: isMobile ? 360 : 620,
            height: isMobile ? 360 : 620,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0x8CBEDEFF),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Content (.cn)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: fpad),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [_buildText(context), _buildImage(context)],
                  )
                : SizedBox(
                    width: double.infinity,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 640),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 56,
                                ),
                                child: _buildText(context),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 32),
                        _buildImage(context),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildText(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isMobile) SizedBox(height: isMobileApp ? 20 : 40),
        // Eyebrow pill (.e)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFDCEBFF),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'FAQ',
            style: ReferralFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: const Color(0xFF041256),
            ),
          ),
        ),
        const SizedBox(height: 18),
        // Heading h1
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: RichText(
            text: TextSpan(
              style: ReferralFonts.poppins(
                fontSize: isMobile ? 40 : 66,
                fontWeight: FontWeight.w700,
                height: 1.06,
                letterSpacing: isMobile ? -1 : -2,
                color: const Color(0xFF041256),
              ),
              children: const [
                TextSpan(text: 'Frequently\nAsked '),
                TextSpan(
                  text: 'Questions',
                  style: TextStyle(color: Color(0xFF0874F8)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Subtitle p
        Text(
          'Find quick answers to common questions about using Taskora.',
          style: ReferralFonts.roboto(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF111E50),
            height: 1.5,
          ),
        ),
        if (isMobile) const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildImage(BuildContext context) {
    return SizedBox(
      width: isMobile ? double.infinity : 520,
      height: isMobile ? 240 : 360,
      child: Image.asset(
        'assets/images/Woman reading Taskora tips on her laptop.png',
        fit: BoxFit.contain,
        alignment: isMobile ? Alignment.bottomCenter : Alignment.bottomRight,
        errorBuilder: (context, error, stackTrace) => Image.asset(
          'assets/images/faq-woman.jpg',
          fit: BoxFit.contain,
          alignment: isMobile ? Alignment.bottomCenter : Alignment.bottomRight,
        ),
      ),
    );
  }
}

/// Accordion Section for FAQ (#p-faq .lst)
class _FaqAccordionSection extends StatefulWidget {
  final bool isMobile;
  final double fpad;

  const _FaqAccordionSection({required this.isMobile, required this.fpad});

  @override
  State<_FaqAccordionSection> createState() => _FaqAccordionSectionState();
}

class _FaqAccordionSectionState extends State<_FaqAccordionSection> {
  // First item open by default, matching HTML
  int? _openIndex = 0;

  static const _faqItems = [
    (
      'What is Taskora?',
      'Taskora is an online marketplace that connects people who need help with trusted, skilled providers for everyday tasks, home jobs and more.',
    ),
    (
      'How does Taskora work?',
      'Post your task with a budget and timeline, compare offers from verified providers, choose the right person, and pay securely when the work is complete.',
    ),
    (
      'Is it free to create an account?',
      'Yes. Creating a Taskora account is free for both service seekers and providers. You only pay the clearly shown fees when you book or complete a task.',
    ),
    (
      'What types of tasks can I post?',
      'You can post cleaning, repairs, moving, gardening, assembly, creative, digital and many other everyday tasks, either locally or remotely.',
    ),
    (
      'How do I find and hire a provider?',
      'Publish your task and review provider profiles, ratings, experience, availability and offers. Select the provider who best fits your needs.',
    ),
    (
      'How do payments work?',
      'Your payment is processed securely and held safely by Taskora. Funds are released to the provider after the task has been completed.',
    ),
    (
      'Are providers on Taskora verified?',
      'Providers complete identity and profile checks. Their ratings, reviews and completed-task history help you choose with confidence.',
    ),
    (
      'Can I leave a review after a task is completed?',
      'Yes. Once a task is complete, you can rate your experience and leave a review to help other members of the Taskora community.',
    ),
    (
      'What is the referral program?',
      'Invite friends to Taskora with your personal referral link. Eligible referrals can unlock rewards for you and the people you invite.',
    ),
    (
      'Can I use Taskora on my mobile device?',
      'Yes. Taskora works on mobile, tablet and desktop, and the Taskora app lets you manage tasks, offers and messages on the go.',
    ),
    (
      'How do I get help if I have an issue?',
      'Our support team is ready to help with your account, task or payment. Contact support from the Help area in your Taskora account.',
    ),
    (
      'How is my personal information protected?',
      'Taskora uses secure systems and responsible privacy practices to protect your personal information and payment details.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        widget.fpad,
        widget.isMobile ? 24 : 32,
        widget.fpad,
        0,
      ),
      child: Column(
        children: List.generate(_faqItems.length, (index) {
          final item = _faqItems[index];
          final isOpen = _openIndex == index;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _FaqItemCard(
              question: item.$1,
              answer: item.$2,
              isOpen: isOpen,
              isMobile: widget.isMobile,
              onTap: () {
                setState(() {
                  _openIndex = isOpen ? null : index;
                });
              },
            ),
          );
        }),
      ),
    );
  }
}

/// Single expandable FAQ Card
class _FaqItemCard extends StatelessWidget {
  final String question;
  final String answer;
  final bool isOpen;
  final bool isMobile;
  final VoidCallback onTap;

  const _FaqItemCard({
    required this.question,
    required this.answer,
    required this.isOpen,
    required this.isMobile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: isOpen ? null : Colors.white,
        gradient: isOpen
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF063781), Color(0xFF0758CF)],
              )
            : null,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isOpen ? const Color(0xFF063781) : const Color(0xFFD5E3F5),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1419466E),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 24,
                  vertical: isMobile ? 14 : 18,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        question,
                        style: ReferralFonts.poppins(
                          fontSize: isMobile ? 15 : 20,
                          fontWeight: FontWeight.w600,
                          color: isOpen
                              ? Colors.white
                              : const Color(0xFF041256),
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      isOpen ? Icons.remove : Icons.add,
                      color: isOpen
                          ? const Color(0xFF8CCBFF)
                          : const Color(0xFF0874F8),
                      size: 22,
                    ),
                  ],
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(width: double.infinity, height: 0),
                secondChild: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isMobile ? 16 : 24,
                    0,
                    isMobile ? 16 : 24,
                    isMobile ? 16 : 20,
                  ),
                  child: Text(
                    answer,
                    style: ReferralFonts.roboto(
                      fontSize: isMobile ? 14 : 15,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFFE3EEFF),
                      height: 1.55,
                    ),
                  ),
                ),
                crossFadeState: isOpen
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 250),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "KEEP EXPLORING" Section (#p-faq .go)
class _FaqExploreSection extends StatelessWidget {
  final bool isMobile;
  final double fpad;
  final PublicReferralProgramsData programsData;

  const _FaqExploreSection({
    required this.isMobile,
    required this.fpad,
    required this.programsData,
  });

  @override
  Widget build(BuildContext context) {
    final referralReward = programsData.providerProgram.referralReward;
    final referralSubtitle = referralReward > 0
        ? 'Invite friends and earn \$${referralReward.toInt()} rewards together.'
        : 'Invite friends and earn rewards together.';

    return Padding(
      padding: EdgeInsets.fromLTRB(
        fpad,
        isMobile ? 44 : 72,
        fpad,
        isMobile ? 44 : 110,
      ),
      child: Column(
        children: [
          // Eyebrow
          Text(
            'KEEP EXPLORING',
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 13 : 15,
              fontWeight: FontWeight.w700,
              letterSpacing: isMobile ? 2.0 : 2.2,
              color: const Color(0xFF0874F8),
            ),
          ),
          const SizedBox(height: 8),
          // Heading
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: ReferralFonts.poppins(
                fontSize: isMobile ? 28 : 38,
                fontWeight: FontWeight.w700,
                height: 1.15,
                letterSpacing: -0.5,
                color: const Color(0xFF041256),
              ),
              children: const [
                TextSpan(text: 'Not Sure '),
                TextSpan(
                  text: 'Where To Go Next?',
                  style: TextStyle(color: Color(0xFF0874F8)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Subtitle
          Text(
            'Jump straight to the page that fits what you need.',
            textAlign: TextAlign.center,
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 15 : 17,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF52617C),
              height: 1.5,
            ),
          ),
          SizedBox(height: isMobile ? 22 : 32),
          // Cards Grid: 4 in a row (desktop) / 2x2 grid (mobile)
          if (isMobile) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _ExploreCard(
                      icon: FontAwesomeIcons.route,
                      title: 'How It Works',
                      subtitle:
                          'Five simple steps from posting a task to getting it done.',
                      action: 'Learn more',
                      route: AppRoutes.howItWorks,
                      isMobile: isMobile,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ExploreCard(
                      icon: FontAwesomeIcons.briefcase,
                      title: 'Become a Provider',
                      subtitle:
                          'Turn your skills into income on your own schedule.',
                      action: 'Get started',
                      route: AppRoutes.becomeProvider,
                      isMobile: isMobile,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _ExploreCard(
                      icon: FontAwesomeIcons.users,
                      title: 'About Us',
                      subtitle: 'Meet Taskora and see what we stand for.',
                      action: 'Read our story',
                      route: AppRoutes.aboutUs,
                      isMobile: isMobile,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ExploreCard(
                      icon: FontAwesomeIcons.gift,
                      title: 'Referral Program',
                      subtitle: referralSubtitle,
                      action: 'See rewards',
                      route: AppRoutes.referralProgram,
                      isMobile: isMobile,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _ExploreCard(
                      icon: FontAwesomeIcons.route,
                      title: 'How It Works',
                      subtitle:
                          'Five simple steps from posting a task to getting it done.',
                      action: 'Learn more',
                      route: AppRoutes.howItWorks,
                      isMobile: isMobile,
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: _ExploreCard(
                      icon: FontAwesomeIcons.briefcase,
                      title: 'Become a Provider',
                      subtitle:
                          'Turn your skills into income on your own schedule.',
                      action: 'Get started',
                      route: AppRoutes.becomeProvider,
                      isMobile: isMobile,
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: _ExploreCard(
                      icon: FontAwesomeIcons.users,
                      title: 'About Us',
                      subtitle: 'Meet Taskora and see what we stand for.',
                      action: 'Read our story',
                      route: AppRoutes.aboutUs,
                      isMobile: isMobile,
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: _ExploreCard(
                      icon: FontAwesomeIcons.gift,
                      title: 'Referral Program',
                      subtitle: referralSubtitle,
                      action: 'See rewards',
                      route: AppRoutes.referralProgram,
                      isMobile: isMobile,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Interactive Explore Card with hover lift and elevated shadow
class _ExploreCard extends StatefulWidget {
  final dynamic icon;
  final String title;
  final String subtitle;
  final String action;
  final String route;
  final bool isMobile;

  const _ExploreCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.route,
    required this.isMobile,
  });

  @override
  State<_ExploreCard> createState() => _ExploreCardState();
}

class _ExploreCardState extends State<_ExploreCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => context.go(widget.route),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
          padding: EdgeInsets.all(widget.isMobile ? 14 : 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFD5E3F5)),
            boxShadow: [
              _isHovered
                  ? const BoxShadow(
                      color: Color(0x2419466E),
                      blurRadius: 26,
                      offset: Offset(0, 12),
                    )
                  : const BoxShadow(
                      color: Color(0x1419466E),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon container (48x48 on desktop, 42x42 on mobile)
              Container(
                width: widget.isMobile ? 42 : 48,
                height: widget.isMobile ? 42 : 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF0874F8),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: widget.icon is IconData
                      ? Icon(
                          widget.icon as IconData,
                          color: Colors.white,
                          size: widget.isMobile ? 16 : 19,
                        )
                      : FaIcon(
                          widget.icon as FaIconData,
                          color: Colors.white,
                          size: widget.isMobile ? 16 : 19,
                        ),
                ),
              ),
              SizedBox(height: widget.isMobile ? 12 : 14),
              // Title
              Text(
                widget.title,
                style: ReferralFonts.poppins(
                  fontSize: widget.isMobile ? 15 : 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF041256),
                ),
              ),
              const SizedBox(height: 4),
              // Subtitle
              Text(
                widget.subtitle,
                style: ReferralFonts.roboto(
                  fontSize: widget.isMobile ? 12.5 : 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF44526E),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              const Spacer(),
              // Action (e.g. Learn more ->)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.action,
                    style: ReferralFonts.roboto(
                      fontSize: widget.isMobile ? 13 : 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0874F8),
                    ),
                  ),
                  const SizedBox(width: 6),
                  FaIcon(
                    FontAwesomeIcons.arrowRight,
                    size: widget.isMobile ? 11 : 13,
                    color: const Color(0xFF0874F8),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
