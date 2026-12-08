import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';
import '../referral_typography.dart';

class ReferralHeroSection extends StatelessWidget {
  final PublicReferralProgramItem seeker;
  final PublicReferralProgramItem provider;

  const ReferralHeroSection({
    super.key,
    this.seeker = const PublicReferralProgramItem(
      program: 'seeker',
      registrationReward: 15,
      referralReward: 10,
      minimumTaskAmount: 100,
    ),
    this.provider = const PublicReferralProgramItem(
      program: 'provider',
      registrationReward: 25,
      referralReward: 15,
      minimumTaskAmount: 100,
    ),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth <= 750;
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 20.0 : AppDimens.pageHPadding,
          ),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(0.17, -0.98), // 100deg in CSS
              end: Alignment(-0.17, 0.98),
              colors: [Color(0xFFF3F9FF), Color(0xFFE4F1FF)],
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppDimens.landingMaxWidth),
              child: isMobile ? _mobileLayout(context) : _desktopLayout(context),
            ),
          ),
        );
      },
    );
  }

  Widget _desktopLayout(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 470),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 60, bottom: 60),
              child: _heroCopy(context, isMobile: false),
            ),
          ),
          const SizedBox(width: 30),
          _heroVisual(isMobile: false),
        ],
      ),
    );
  }

  Widget _mobileLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heroCopy(context, isMobile: true),
          const SizedBox(height: 28),
          Center(child: _heroVisual(isMobile: true)),
        ],
      ),
    );
  }

  Widget _heroCopy(BuildContext context, {required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Pillx badge: #p-ref .pillx
        Container(
          padding: EdgeInsets.fromLTRB(8, isMobile ? 6 : 7, 16, isMobile ? 6 : 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F0874F8),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0874F8),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'REFERRAL',
                  style: ReferralFonts.roboto(
                    color: Colors.white,
                    fontSize: isMobile ? 11 : 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Program',
                style: ReferralFonts.roboto(
                  color: const Color(0xFF0874F8),
                  fontSize: isMobile ? 13 : 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // H1 Title: #p-ref h1
        Text.rich(
          TextSpan(
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 40 : 66,
              fontWeight: FontWeight.w700,
              height: 1.06,
              letterSpacing: isMobile ? -1.0 : -2.0,
              color: const Color(0xFF041256),
            ),
            children: const [
              TextSpan(text: 'Share Taskora.\nEarn Rewards\n'),
              TextSpan(
                text: 'Together.',
                style: TextStyle(color: Color(0xFF0874F8)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Subtitle paragraph: #p-ref .hc p
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(
            'Use Taskora, reach \$200 threshold to unlock your Welcome Bonus, and earn rewards by referring friends!',
            style: ReferralFonts.roboto(
              color: const Color(0xFF30405F),
              fontSize: isMobile ? 15 : 18,
              fontWeight: FontWeight.w500,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 26),
        // Buttons with hover animation translateY(-2px): #p-ref .btn:hover
        Wrap(
          spacing: isMobile ? 10 : 12,
          runSpacing: 10,
          children: [
            // Start Referring (.btn.f)
            _HeroHoverButton(
              onTap: () => context.go(AppRoutes.signup),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 22 : 28,
                  vertical: isMobile ? 14 : 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0874F8),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x470874F8),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Start Referring',
                      style: ReferralFonts.roboto(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // How It Works (.btn.o)
            _HeroHoverButton(
              onTap: () {},
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 22 : 28,
                  vertical: isMobile ? 14 : 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFF0874F8), width: 1.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.play_arrow, color: Color(0xFF071451), size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'How It Works',
                      style: ReferralFonts.roboto(
                        color: const Color(0xFF071451),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _heroVisual({required bool isMobile}) {
    final width = isMobile ? 340.0 : 520.0;
    final height = isMobile ? 300.0 : 430.0;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          // Background layered accent arch
          Positioned(
            left: isMobile ? 0 : 0,
            right: isMobile ? 24 : 35,
            top: isMobile ? 5 : 8,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFD6E9FD),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(isMobile ? 150 : 200),
                  topRight: Radius.circular(isMobile ? 150 : 200),
                ),
              ),
            ),
          ),
          // Main Asset Image sitting inside arch shape, cleanly framing the people
          Positioned(
            left: isMobile ? 16 : 30,
            right: 0,
            top: isMobile ? 15 : 20,
            bottom: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(isMobile ? 150 : 200),
                topRight: Radius.circular(isMobile ? 150 : 200),
              ),
              child: Image.asset(
                'assets/images/referral_program_top_potion_image.png',
                fit: BoxFit.cover,
                alignment: const Alignment(0.1, 0.25),
              ),
            ),
          ),
          // Floating Badge Left ($15 Welcome Credit) -> Overlaps left edge of arch
          Positioned(
            left: isMobile ? -6 : -14,
            top: isMobile ? 20 : 50,
            child: _rewardBadge(
              amount: '\$${seeker.registrationReward.toInt()}',
              title: 'Welcome Credit',
              subtitle: '(Seekers)',
              isMobile: isMobile,
            ),
          ),
          // Floating Badge Right ($25 Registration Bonus) -> Overlaps right edge of arch
          Positioned(
            right: -6,
            top: isMobile ? 100 : 150,
            child: _rewardBadge(
              amount: '\$${provider.registrationReward.toInt()}',
              title: 'Registration Bonus',
              subtitle: '(Providers)',
              isMobile: isMobile,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rewardBadge({
    required String amount,
    required String title,
    required String subtitle,
    required bool isMobile,
  }) {
    return Container(
      padding: isMobile
          ? const EdgeInsets.fromLTRB(8, 8, 12, 8)
          : const EdgeInsets.fromLTRB(12, 12, 18, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isMobile ? 13 : 16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E19466E),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isMobile ? 34 : 44,
            height: isMobile ? 34 : 44,
            decoration: BoxDecoration(
              color: const Color(0xFF0874F8),
              borderRadius: BorderRadius.circular(isMobile ? 10 : 13),
            ),
            child: Icon(
              Icons.card_giftcard_outlined,
              color: Colors.white,
              size: isMobile ? 18 : 22,
            ),
          ),
          SizedBox(width: isMobile ? 8 : 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                amount,
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 19 : 26,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF041256),
                  height: 1.1,
                ),
              ),
              Text(
                '$title\n$subtitle',
                style: ReferralFonts.roboto(
                  fontSize: isMobile ? 11 : 13,
                  color: const Color(0xFF44526E),
                  height: 1.3,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Hover animation button matching HTML's transition: transform .15s
class _HeroHoverButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _HeroHoverButton({required this.child, required this.onTap});

  @override
  State<_HeroHoverButton> createState() => _HeroHoverButtonState();
}

class _HeroHoverButtonState extends State<_HeroHoverButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
          child: widget.child,
        ),
      ),
    );
  }
}
