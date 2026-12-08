import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/app_promo_banner.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

// ─── Layout Constants ──────────────────────────────────────────────────────────

const double _maxWidth = 1280.0;
const Color _primaryBlue = Color(0xFF0874F8);
const Color _darkNavy = Color(0xFF041256);
const Color _deepNavy = Color(0xFF06144F);

// ─── Step Model ───────────────────────────────────────────────────────────────

class _Step {
  final String number;
  final String title;
  final String intro;
  final String outro;
  final String imageAsset;
  final dynamic icon;
  final BoxFit imageFit;

  const _Step({
    required this.number,
    required this.title,
    required this.intro,
    required this.outro,
    required this.imageAsset,
    required this.icon,
    this.imageFit = BoxFit.cover,
  });
}

// ─── Step Data from HTML (#p-how) ─────────────────────────────────────────────

const _seekerSteps = [
  _Step(
    number: '1',
    title: 'Post Your Service',
    intro:
        'Create a task with clear details, describe exactly what you need, and add important requirements so providers can understand your expectations.',
    outro: 'Clear task details attract the right providers.',
    imageAsset: 'assets/images/post_your_service.png',
    icon: FontAwesomeIcons.penToSquare,
    imageFit: BoxFit.cover,
  ),
  _Step(
    number: '2',
    title: 'Receive Bids from Providers',
    intro:
        'Once your task is posted, relevant providers can review your requirements, submit their bids, and share their pricing for your consideration.',
    outro: 'Compare offers and find the best match for your needs.',
    imageAsset: 'assets/images/receive_bids_from_providers.png',
    icon: FontAwesomeIcons.inbox,
    imageFit: BoxFit.fill,
  ),
  _Step(
    number: '3',
    title: 'Select the Right Provider',
    intro:
        'Compare incoming bids, review provider profiles, and choose the person who best matches your budget, preferred timeline, and expectations.',
    outro: 'Choose confidently, with complete control.',
    imageAsset: 'assets/images/select_the_right_provider.png',
    icon: FontAwesomeIcons.userCheck,
    imageFit: BoxFit.cover,
  ),
  _Step(
    number: '4',
    title: 'Make Secure Payment',
    intro:
        'Complete your payment securely through TASKORA, where your funds are safely held until the provider finishes the agreed service.',
    outro: 'Your payment stays protected until the work is completed.',
    imageAsset: 'assets/images/make_a_secure_payment.png',
    icon: FontAwesomeIcons.shieldHalved,
    imageFit: BoxFit.cover,
  ),
  _Step(
    number: '5',
    title: 'Get the Task Done',
    intro:
        'Your selected provider completes the service as agreed, while you can stay connected through TASKORA and share updates whenever needed.',
    outro: 'Enjoy a smooth journey from bid to final result.',
    imageAsset: 'assets/images/get_the_task_done.png',
    icon: FontAwesomeIcons.circleCheck,
    imageFit: BoxFit.cover,
  ),
];

const _providerSteps = [
  _Step(
    number: '1',
    title: 'Browse Posted Tasks',
    intro:
        'Explore available tasks posted by seekers, filter opportunities that match your skills, and find jobs that suit your expertise.',
    outro: 'Find tasks that match your skills and experience.',
    imageAsset: 'assets/images/browse_poster_task.png',
    icon: FontAwesomeIcons.magnifyingGlass,
    imageFit: BoxFit.cover,
  ),
  _Step(
    number: '2',
    title: 'Submit Your Bid',
    intro:
        'Found a task that interests you? Send a competitive bid with your pricing, experience, and approach to show why you\'re the right fit.',
    outro: 'A strong bid brings better opportunities your way.',
    imageAsset: 'assets/images/submit_your_bid.png',
    icon: FontAwesomeIcons.paperPlane,
    imageFit: BoxFit.cover,
  ),
  _Step(
    number: '3',
    title: 'Get Accepted by the Seeker',
    intro:
        'Once the seeker reviews your bid and selects you, you\'ll receive confirmation and can prepare to complete the requested task.',
    outro: 'Get selected and move forward with confidence.',
    imageAsset: 'assets/images/get_accepted_by_seeker.png',
    icon: FontAwesomeIcons.userCheck,
    imageFit: BoxFit.cover,
  ),
  _Step(
    number: '4',
    title: 'Complete the Task',
    intro:
        'Deliver quality work, follow the seeker\'s instructions, and maintain clear communication to ensure a smooth and successful experience.',
    outro: 'Quality work creates trust and lasting opportunities.',
    imageAsset: 'assets/images/complete_the_task.png',
    icon: FontAwesomeIcons.screwdriverWrench,
    imageFit: BoxFit.cover,
  ),
  _Step(
    number: '5',
    title: 'Receive Your Payment',
    intro:
        'Once the seeker confirms completion, your payment is securely released to your registered account, rewarding your hard work.',
    outro: 'Get rewarded for every successfully completed task.',
    imageAsset: 'assets/images/receive_your_payment.png',
    icon: FontAwesomeIcons.wallet,
    imageFit: BoxFit.cover,
  ),
];

// ─── Main Page ────────────────────────────────────────────────────────────────

class HowItWorksPage extends ConsumerStatefulWidget {
  const HowItWorksPage({super.key});

  @override
  ConsumerState<HowItWorksPage> createState() => _HowItWorksPageState();
}

class _HowItWorksPageState extends ConsumerState<HowItWorksPage>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _journeyTabsKey = GlobalKey();
  bool _showProviderJourney = false;
  bool _hasScrolledToJourney = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToJourneyTabsIfRequested(BuildContext context) {
    if (_hasScrolledToJourney ||
        GoRouterState.of(context).uri.queryParameters['section'] != 'journey') {
      return;
    }

    _hasScrolledToJourney = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _scrollToJourneyTabs();
    });
  }

  void _scrollToJourneyTabs() {
    final targetContext = _journeyTabsKey.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

  @override
  Widget build(BuildContext context) {
    _scrollToJourneyTabsIfRequested(context);
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    // Fetch dynamic public referral programs if needed for rewards context
    final programsAsync = ref.watch(publicReferralProgramsProvider);
    final programsData =
        programsAsync.asData?.value ?? const PublicReferralProgramsData();

    final mainSidebar = Sidebar(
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
              child: mainSidebar,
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
                  _HowItWorksHero(
                    isMobile: isMobile,
                    onSeeHowItWorks: _scrollToJourneyTabs,
                  ),
                  _HowItWorksTrustBar(isMobile: isMobile),
                  _HowItWorksJourney(
                    key: _journeyTabsKey,
                    showProviderJourney: _showProviderJourney,
                    programsData: programsData,
                    onAudienceChanged: (showProvider) {
                      setState(() => _showProviderJourney = showProvider);
                    },
                  ),
                  const SizedBox(height: 64),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: _maxWidth),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 16 : 48,
                        ),
                        child: const AppPromoBanner(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 64),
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

// ─── Hero Section ─────────────────────────────────────────────────────────────

class _HowItWorksHero extends StatelessWidget {
  final bool isMobile;
  final VoidCallback onSeeHowItWorks;

  const _HowItWorksHero({
    required this.isMobile,
    required this.onSeeHowItWorks,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF8FBFF),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 48,
        vertical: isMobile ? 40 : 48,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeroContent(context),
                    const SizedBox(height: 40),
                    const _HeroVisual(isMobile: true),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 590,
                      child: Transform.translate(
                        offset: const Offset(0, -28),
                        child: _buildHeroContent(context),
                      ),
                    ),
                    const SizedBox(width: 40),
                    const Expanded(
                      child: _HeroVisual(isMobile: false),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildHeroContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ONE TRUSTED MARKETPLACE',
          style: ReferralFonts.poppins(
            fontSize: isMobile ? 13 : 13,
            fontWeight: FontWeight.w700,
            color: _primaryBlue,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: RichText(
            text: TextSpan(
              style: ReferralFonts.poppins(
                fontSize: isMobile ? 40 : 66,
                fontWeight: FontWeight.w700,
                color: _darkNavy,
                height: isMobile ? 1.1 : 1.06,
                letterSpacing: isMobile ? -1 : -2,
              ),
              children: [
                TextSpan(
                  text: isMobile ? 'Two Simple Paths.\n' : 'Two Simple Paths.\n',
                ),
                const TextSpan(
                  text: 'One Great Result.',
                  style: TextStyle(color: _primaryBlue),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: isMobile ? 16 : 8),
        Text(
          'Whether you need help or provide it, Taskora makes every step simple, secure, and transparent.',
          style: ReferralFonts.roboto(
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: _deepNavy,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 24),
        isMobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HeroActionButton(
                    label: 'Post a Task',
                    isPrimary: true,
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => context.go(RouteNames.postTask),
                  ),
                  const SizedBox(height: 12),
                  _HeroActionButton(
                    label: 'See How It Works',
                    isPrimary: false,
                    icon: Icons.play_arrow_rounded,
                    onPressed: onSeeHowItWorks,
                  ),
                ],
              )
            : Row(
                children: [
                  _HeroActionButton(
                    label: 'Post a Task',
                    isPrimary: true,
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => context.go(RouteNames.postTask),
                  ),
                  const SizedBox(width: 16),
                  _HeroActionButton(
                    label: 'See How It Works',
                    isPrimary: false,
                    icon: Icons.play_arrow_rounded,
                    onPressed: onSeeHowItWorks,
                  ),
                ],
              ),
      ],
    );
  }
}

// ─── Hero Action Button with Web Hover ────────────────────────────────────────

class _HeroActionButton extends StatefulWidget {
  final String label;
  final bool isPrimary;
  final dynamic icon;
  final VoidCallback onPressed;

  const _HeroActionButton({
    required this.label,
    required this.isPrimary,
    required this.icon,
    required this.onPressed,
  });

  @override
  State<_HeroActionButton> createState() => _HeroActionButtonState();
}

class _HeroActionButtonState extends State<_HeroActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: widget.isPrimary
                ? (_isHovered ? const Color(0xFF065FCC) : _primaryBlue)
                : (_isHovered ? const Color(0xFFF0F7FF) : Colors.white),
            borderRadius: BorderRadius.circular(widget.isPrimary ? 12 : 999),
            border: widget.isPrimary
                ? null
                : Border.all(color: _primaryBlue, width: 1),
            boxShadow: widget.isPrimary && _isHovered
                ? const [
                    BoxShadow(
                      color: Color(0x330874F8),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!widget.isPrimary) ...[
                Icon(widget.icon, size: 20, color: _primaryBlue),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: ReferralFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: widget.isPrimary ? Colors.white : _primaryBlue,
                ),
              ),
              if (widget.isPrimary) ...[
                const SizedBox(width: 8),
                Icon(widget.icon, size: 20, color: Colors.white),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Hero Visual (Blob + Image + 4 Floating Badges) ───────────────────────────

class _HeroVisual extends StatelessWidget {
  final bool isMobile;

  const _HeroVisual({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final height = isMobile ? 330.0 : 400.0;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Background Blob
          Positioned(
            left: isMobile ? 40 : 80,
            right: isMobile ? 36 : 40,
            top: isMobile ? 55 : 86,
            bottom: isMobile ? 8 : 0,
            child: Transform.rotate(
              angle: -0.035,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: Color(0xFFE0F1FF),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(198),
                    topRight: Radius.circular(215),
                    bottomLeft: Radius.circular(235),
                    bottomRight: Radius.circular(178),
                  ),
                ),
              ),
            ),
          ),

          // Woman Image
          Positioned(
            left: isMobile ? 60 : 100,
            right: isMobile ? 60 : 66,
            top: 0,
            bottom: isMobile ? 10 : 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(195),
                topRight: Radius.circular(195),
              ),
              child: Image.asset(
                'assets/images/woman using Taskora on her phone.png',
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                errorBuilder: (_, __, ___) => const ColoredBox(
                  color: Color(0xFFCFE3FB),
                ),
              ),
            ),
          ),

          // Floating Badge 1: Top Left - "You've got a new bid!"
          Positioned(
            top: isMobile ? 30 : 44,
            left: isMobile ? 0 : 0,
            child: Transform.rotate(
              angle: -0.05,
              child: _FloatingBadge(
                isMobile: isMobile,
                icon: FontAwesomeIcons.gavel,
                text: "You've got a new bid!",
                iconBg: const Color(0xFFEAF3FF),
                iconColor: _primaryBlue,
              ),
            ),
          ),

          // Floating Badge 2: Mid Right - "You've been selected!"
          Positioned(
            top: isMobile ? 96 : 118,
            right: isMobile ? 0 : -20,
            child: Transform.rotate(
              angle: 0.05,
              child: _FloatingBadge(
                isMobile: isMobile,
                icon: FontAwesomeIcons.userCheck,
                text: "You've been selected!",
                iconBg: const Color(0xFFEAF3FF),
                iconColor: _primaryBlue,
              ),
            ),
          ),

          // Floating Badge 3: Lower Left - "Task Completed!" with decorative accents
          Positioned(
            top: isMobile ? 196 : 236,
            left: isMobile ? 0 : -10,
            child: Transform.rotate(
              angle: -0.06,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 12 : 20,
                      vertical: isMobile ? 9 : 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x260F2F59),
                          blurRadius: 30,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: _primaryBlue,
                          size: isMobile ? 19 : 28,
                        ),
                        SizedBox(width: isMobile ? 7 : 10),
                        Text(
                          'Task Completed!',
                          style: ReferralFonts.poppins(
                            fontSize: isMobile ? 12 : 16,
                            fontWeight: FontWeight.w700,
                            color: _deepNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isMobile) ...[
                    Positioned(
                      left: -8,
                      top: 12,
                      child: Transform.rotate(
                        angle: 0.79,
                        child: Container(
                          width: 15,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _primaryBlue,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 28,
                      top: -28,
                      child: Transform.rotate(
                        angle: 1.48,
                        child: Container(
                          width: 20,
                          height: 3,
                          decoration: BoxDecoration(
                            color: _primaryBlue,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Floating Badge 4: Bottom Right - "You've been paid!" (Green badge)
          Positioned(
            top: isMobile ? 262 : 296,
            right: isMobile ? 0 : -10,
            child: Transform.rotate(
              angle: -0.05,
              child: _FloatingBadge(
                isMobile: isMobile,
                icon: FontAwesomeIcons.wallet,
                text: "You've been paid!",
                iconBg: const Color(0xFFE3F7EA),
                iconColor: const Color(0xFF17A34A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  final bool isMobile;
  final dynamic icon;
  final String text;
  final Color iconBg;
  final Color iconColor;

  const _FloatingBadge({
    required this.isMobile,
    required this.icon,
    required this.text,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 8 : 10,
        isMobile ? 7 : 10,
        isMobile ? 11 : 16,
        isMobile ? 7 : 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x260F2F59),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isMobile ? 24 : 32,
            height: isMobile ? 24 : 32,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: FaIcon(
                icon,
                color: iconColor,
                size: isMobile ? 12 : 16,
              ),
            ),
          ),
          SizedBox(width: isMobile ? 7 : 10),
          Text(
            text,
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 12 : 14,
              fontWeight: FontWeight.w700,
              color: _deepNavy,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Trust Bar Section ────────────────────────────────────────────────────────

class _HowItWorksTrustBar extends StatelessWidget {
  final bool isMobile;

  const _HowItWorksTrustBar({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    const items = [
      _TrustData(
        icon: Icons.shield_outlined,
        title: 'Safe & Secure',
        description: 'Protected payments and secure transactions for all.',
      ),
      _TrustData(
        icon: Icons.compare_arrows_rounded,
        title: 'More Opportunities',
        description:
            'Compare bids or discover tasks that match your skills.',
      ),
      _TrustData(
        icon: Icons.groups_outlined,
        title: 'Trusted Community',
        description: 'Connect with reliable people and build your reputation.',
      ),
      _TrustData(
        icon: Icons.phone_android_outlined,
        title: 'Smart Management',
        description: 'Post, bid, track and manage tasks on the go.',
      ),
    ];

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF063781), Color(0xFF0758CF)],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 14 : 48,
        vertical: 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: isMobile
              ? Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _TrustItem(item: items[0], isMobile: true),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _TrustItem(item: items[1], isMobile: true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _TrustItem(item: items[2], isMobile: true),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _TrustItem(item: items[3], isMobile: true),
                        ),
                      ],
                    ),
                  ],
                )
              : IntrinsicHeight(
                  child: Row(
                    children: items.asMap().entries.map((e) {
                      final isLast = e.key == items.length - 1;
                      return Expanded(
                        child: Container(
                          decoration: isLast
                              ? null
                              : const BoxDecoration(
                                  border: Border(
                                    right: BorderSide(
                                      color: Color(0x47FFFFFF),
                                    ),
                                  ),
                                ),
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: _TrustItem(item: e.value, isMobile: false),
                        ),
                      );
                    }).toList(),
                  ),
                ),
        ),
      ),
    );
  }
}

class _TrustData {
  final dynamic icon;
  final String title;
  final String description;

  const _TrustData({
    required this.icon,
    required this.title,
    required this.description,
  });
}

class _TrustItem extends StatelessWidget {
  final _TrustData item;
  final bool isMobile;

  const _TrustItem({required this.item, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.icon,
              color: const Color(0xFF1469D7),
              size: 19,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: ReferralFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  style: ReferralFonts.roboto(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFD8E8FF),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(item.icon, color: Colors.white, size: 30),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.title,
                style: ReferralFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                item.description,
                style: ReferralFonts.roboto(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withValues(alpha: 0.88),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Journey Section (Header + Toggle + Banner + Steps Timeline) ──────────────

class _HowItWorksJourney extends StatelessWidget {
  final bool showProviderJourney;
  final PublicReferralProgramsData programsData;
  final ValueChanged<bool> onAudienceChanged;

  const _HowItWorksJourney({
    super.key,
    required this.showProviderJourney,
    required this.programsData,
    required this.onAudienceChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    final steps = showProviderJourney ? _providerSteps : _seekerSteps;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 48,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Column(
            children: [
              SizedBox(height: isMobile ? 40 : 64),

              // Journey Header
              Text(
                'ONE PLATFORM. TWO WAYS TO GROW.',
                textAlign: TextAlign.center,
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 13 : 15,
                  fontWeight: FontWeight.w700,
                  color: _primaryBlue,
                  letterSpacing: isMobile ? 2.0 : 2.2,
                ),
              ),
              const SizedBox(height: 8),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: ReferralFonts.poppins(
                    fontSize: isMobile ? 28 : 38,
                    fontWeight: FontWeight.w700,
                    color: _darkNavy,
                    height: 1.15,
                    letterSpacing: -0.5,
                  ),
                  children: const [
                    TextSpan(text: 'Five Simple Steps. '),
                    TextSpan(
                      text: 'Endless Possibilities.',
                      style: TextStyle(color: Color(0xFF025FE0)),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isMobile ? 8 : 6),
              Text(
                'Find the right help or turn your skills into opportunities. With Taskora, getting started has never been easier.',
                textAlign: TextAlign.center,
                style: ReferralFonts.roboto(
                  fontSize: isMobile ? 15 : 17,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF60708C),
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 24),

              // Audience Toggle (Seeker vs Provider)
              _AudienceToggle(
                showProviderJourney: showProviderJourney,
                onChanged: onAudienceChanged,
              ),
              SizedBox(height: isMobile ? 24 : 40),

              // Action Banner
              _JourneyActionBanner(
                isProvider: showProviderJourney,
                isMobile: isMobile,
              ),
              const SizedBox(height: 24),

              // Animated Timeline Steps
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: isMobile
                    ? Column(
                        key: ValueKey(showProviderJourney),
                        children: steps
                            .asMap()
                            .entries
                            .map((e) => _MobileTimelineStep(step: e.value))
                            .toList(),
                      )
                    : _DesktopTimeline(
                        key: ValueKey(showProviderJourney),
                        steps: steps,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Audience Toggle ──────────────────────────────────────────────────────────

class _AudienceToggle extends StatelessWidget {
  final bool showProviderJourney;
  final ValueChanged<bool> onChanged;

  const _AudienceToggle({
    required this.showProviderJourney,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 460,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FD),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleOption(
              label: 'For Service Seekers',
              eyebrow: 'I NEED A SERVICE',
              icon: FontAwesomeIcons.user,
              isSelected: !showProviderJourney,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _ToggleOption(
              label: 'For Service Providers',
              eyebrow: 'I WANT TO EARN',
              icon: FontAwesomeIcons.screwdriverWrench,
              isSelected: showProviderJourney,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleOption extends StatelessWidget {
  final String label;
  final String eyebrow;
  final dynamic icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleOption({
    required this.label,
    required this.eyebrow,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: Color(0x17041256),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFE0EEFF)
                      : const Color(0xFFDCE6F3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: FaIcon(
                    icon,
                    size: 15,
                    color: isSelected ? _primaryBlue : const Color(0xFF60708C),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      eyebrow,
                      maxLines: 1,
                      style: ReferralFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? const Color(0xFF071451)
                            : const Color(0xFF60708C),
                        letterSpacing: 0.6,
                      ),
                    ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ReferralFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? const Color(0xFF071451)
                            : const Color(0xFF44526E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Journey Action Banner ────────────────────────────────────────────────────

class _JourneyActionBanner extends StatefulWidget {
  final bool isProvider;
  final bool isMobile;

  const _JourneyActionBanner({
    required this.isProvider,
    required this.isMobile,
  });

  @override
  State<_JourneyActionBanner> createState() => _JourneyActionBannerState();
}

class _JourneyActionBannerState extends State<_JourneyActionBanner> {
  bool _btnHovered = false;

  @override
  Widget build(BuildContext context) {
    final checklist = widget.isProvider
        ? [
            'Choose tasks that fit you',
            'Get paid securely',
            'Build your reputation',
          ]
        : [
            'Compare provider bids',
            'Protected payments',
            'Trusted community',
          ];

    final tag = widget.isProvider
        ? 'GROW YOUR BUSINESS'
        : 'GET HELP WITH CONFIDENCE';
    final title = widget.isProvider
        ? 'Turn your skills into trusted work'
        : 'Your task, handled from start to finish';
    final desc = widget.isProvider
        ? 'Find the right tasks and build your reputation.'
        : 'Post what you need and let reliable local professionals come to you.';
    final buttonLabel = widget.isProvider ? 'Join as a Provider' : 'Post a Task';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF063781), Color(0xFF0758CF)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Decorative background circles
          Positioned(
            right: -60,
            top: -90,
            width: 260,
            height: 260,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            right: 140,
            bottom: -110,
            width: 200,
            height: 200,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),

          // Content
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.isMobile ? 16 : 32,
              vertical: widget.isMobile ? 20 : 26,
            ),
            child: widget.isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tag,
                                  style: ReferralFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFBFE0FF),
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  title,
                                  style: ReferralFonts.poppins(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  desc,
                                  style: ReferralFonts.roboto(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFFE3F0FF),
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: checklist.map((item) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF8CCBFF),
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                item,
                                style: ReferralFonts.roboto(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      _buildBannerButton(buttonLabel, fullWidth: true),
                    ],
                  )
                : Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tag,
                              style: ReferralFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFBFE0FF),
                                letterSpacing: 1.8,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              title,
                              style: ReferralFonts.poppins(
                                fontSize: 29,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              desc,
                              style: ReferralFonts.roboto(
                                fontSize: 17,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFFE3F0FF),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Container(
                        decoration: const BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: Color(0x40FFFFFF),
                            ),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: checklist.map((item) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.5),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xFF8CCBFF),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 9),
                                  Text(
                                    item,
                                    style: ReferralFonts.roboto(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(width: 20),
                      _buildBannerButton(buttonLabel, fullWidth: false),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerButton(String label, {required bool fullWidth}) {
    return MouseRegion(
      onEnter: (_) => setState(() => _btnHovered = true),
      onExit: (_) => setState(() => _btnHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          if (widget.isProvider) {
            context.go(AppRoutes.becomeProvider);
          } else {
            context.go(RouteNames.postTask);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: fullWidth ? double.infinity : null,
          padding: EdgeInsets.symmetric(
            horizontal: widget.isMobile ? 20 : 28,
            vertical: widget.isMobile ? 13 : 16,
          ),
          decoration: BoxDecoration(
            color: _btnHovered ? const Color(0xFFF3F8FF) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: _btnHovered
                ? const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: ReferralFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0758CF),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: Color(0xFF0758CF),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Desktop Timeline (Alternating Card <-> Number <-> Visual) ───────────────

class _DesktopTimeline extends StatelessWidget {
  final List<_Step> steps;

  const _DesktopTimeline({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: steps.asMap().entries.map((entry) {
          final index = entry.key;
          final isCardOnLeft = index.isEven;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: isCardOnLeft
                      ? _DesktopStepCard(step: entry.value)
                      : _DesktopStepVisual(step: entry.value),
                ),
                SizedBox(
                  width: 112,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Positioned.fill(
                        child: CustomPaint(painter: _DashedTimelinePainter()),
                      ),
                      _TimelineNumberBadge(number: entry.value.number),
                    ],
                  ),
                ),
                Expanded(
                  child: isCardOnLeft
                      ? _DesktopStepVisual(step: entry.value)
                      : _DesktopStepCard(step: entry.value),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Desktop Step Card with Web Hover ─────────────────────────────────────────

class _DesktopStepCard extends StatefulWidget {
  final _Step step;

  const _DesktopStepCard({required this.step});

  @override
  State<_DesktopStepCard> createState() => _DesktopStepCardState();
}

class _DesktopStepCardState extends State<_DesktopStepCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered
                ? _primaryBlue.withValues(alpha: 0.45)
                : const Color(0xFFDCEBFC),
            width: 1,
          ),
          boxShadow: _isHovered
              ? const [
                  BoxShadow(
                    color: Color(0x14041256),
                    blurRadius: 24,
                    offset: Offset(0, 8),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x08041256),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: FaIcon(
                  widget.step.icon,
                  color: _primaryBlue,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.step.title,
                    style: ReferralFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: _primaryBlue,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.step.intro,
                    style: ReferralFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF3A4866),
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.step.outro,
                      style: ReferralFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: _primaryBlue,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Desktop Step Visual with Subtle Image Hover Zoom ─────────────────────────

class _DesktopStepVisual extends StatefulWidget {
  final _Step step;

  const _DesktopStepVisual({required this.step});

  @override
  State<_DesktopStepVisual> createState() => _DesktopStepVisualState();
}

class _DesktopStepVisualState extends State<_DesktopStepVisual> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: const Color(0xFFDCEBFC),
            borderRadius: BorderRadius.circular(20),
            image: DecorationImage(
              image: AssetImage(widget.step.imageAsset),
              fit: widget.step.imageFit,
              alignment: Alignment.center,
              scale: _isHovered ? 0.97 : 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Mobile Timeline Step (Visual First, Card Below) ──────────────────────────

class _MobileTimelineStep extends StatelessWidget {
  final _Step step;

  const _MobileTimelineStep({required this.step});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Step visual on top (height 190, radius 20)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 190,
              width: double.infinity,
              child: Image.asset(
                step.imageAsset,
                fit: step.imageFit,
                alignment: Alignment.center,
                errorBuilder: (_, __, ___) => const ColoredBox(
                  color: Color(0xFFDCEBFC),
                  child: Center(
                    child: Icon(
                      Icons.image_outlined,
                      color: _primaryBlue,
                      size: 32,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Step card below
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFDCEBFC),
                width: 1,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x08041256),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: FaIcon(
                      step.icon,
                      color: _primaryBlue,
                      size: 19,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: _primaryBlue,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              step.number,
                              style: ReferralFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              step.title,
                              style: ReferralFonts.poppins(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: _primaryBlue,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        step.intro,
                        style: ReferralFonts.roboto(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF3A4866),
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF3FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          step.outro,
                          style: ReferralFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: _primaryBlue,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Center Timeline Number Badge ─────────────────────────────────────────────

class _TimelineNumberBadge extends StatelessWidget {
  final String number;

  const _TimelineNumberBadge({required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: _primaryBlue.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: _primaryBlue,
          shape: BoxShape.circle,
        ),
        child: Text(
          number,
          style: ReferralFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// ─── Dashed Line CustomPainter ────────────────────────────────────────────────

class _DashedTimelinePainter extends CustomPainter {
  const _DashedTimelinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF9BC5F7)
      ..strokeWidth = 1.5;
    const dashHeight = 5.0;
    const gap = 5.0;
    var y = 0.0;
    final x = size.width / 2;

    while (y < size.height) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, math.min(y + dashHeight, size.height)),
        paint,
      );
      y += dashHeight + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedTimelinePainter oldDelegate) => false;
}
