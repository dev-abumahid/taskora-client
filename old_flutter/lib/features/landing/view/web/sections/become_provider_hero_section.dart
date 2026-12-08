import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';

const Color _primaryBlue = Color(0xFF0874F8);
const Color _darkNavy = Color(0xFF041256);
const Color _deepNavy = Color(0xFF06144E);

class BecomeProviderHeroSection extends StatelessWidget {
  final VoidCallback onHowItWorksPressed;
  final PublicReferralProgramsData? programsData;

  const BecomeProviderHeroSection({
    super.key,
    required this.onHowItWorksPressed,
    this.programsData,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 860;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-1.0, -0.2),
          end: Alignment(1.0, 0.2),
          colors: [Color(0xFFF3F9FF), Color(0xFFE4F1FF)],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 48,
        vertical: isMobile ? 28 : 64,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HeroVisual(isMobile: true),
                    const SizedBox(height: 28),
                    _HeroCopy(
                      isMobile: true,
                      onHowItWorksPressed: onHowItWorksPressed,
                      programsData: programsData,
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 6,
                      child: _HeroCopy(
                        isMobile: false,
                        onHowItWorksPressed: onHowItWorksPressed,
                        programsData: programsData,
                      ),
                    ),
                    const SizedBox(width: 48),
                    const Expanded(
                      flex: 5,
                      child: _HeroVisual(isMobile: false),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  final bool isMobile;
  final VoidCallback onHowItWorksPressed;
  final PublicReferralProgramsData? programsData;

  const _HeroCopy({
    required this.isMobile,
    required this.onHowItWorksPressed,
    this.programsData,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Pill Badge
        Container(
          padding: const EdgeInsets.fromLTRB(8, 7, 16, 7),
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
                  color: _primaryBlue,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'BECOME A',
                  style: ReferralFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Provider',
                style: ReferralFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _primaryBlue,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Heading
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: RichText(
            text: TextSpan(
              style: ReferralFonts.poppins(
                fontSize: isMobile ? 40 : 66,
                fontWeight: FontWeight.w700,
                color: _darkNavy,
                height: 1.06,
                letterSpacing: isMobile ? -1 : -2,
              ),
              children: const [
                TextSpan(text: 'Turn Your Skills\ninto Income\nwith '),
                TextSpan(
                  text: 'TASKORA',
                  style: TextStyle(color: _primaryBlue),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Subtitle
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'Find local tasks, offer your services, get hired, and earn on your own schedule.',
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 15 : 17,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF30405F),
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 26),

        // Action Buttons
        isMobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HeroButton(
                    label: 'Become a Provider',
                    icon: Icons.arrow_forward_rounded,
                    isPrimary: true,
                    onPressed: () => context.go(
                      AppRoutes.signup,
                      extra: {'initialRole': 'provider'},
                    ),
                  ),
                  const SizedBox(height: 12),
                  _HeroButton(
                    label: 'How It Works',
                    icon: Icons.play_circle_fill_rounded,
                    isPrimary: false,
                    onPressed: onHowItWorksPressed,
                  ),
                ],
              )
            : Row(
                children: [
                  _HeroButton(
                    label: 'Become a Provider',
                    icon: Icons.arrow_forward_rounded,
                    isPrimary: true,
                    onPressed: () => context.go(
                      AppRoutes.signup,
                      extra: {'initialRole': 'provider'},
                    ),
                  ),
                  const SizedBox(width: 14),
                  _HeroButton(
                    label: 'How It Works',
                    icon: Icons.play_circle_fill_rounded,
                    isPrimary: false,
                    onPressed: onHowItWorksPressed,
                  ),
                ],
              ),
        const SizedBox(height: 24),

        // Trust Badges
        Wrap(
          spacing: 28,
          runSpacing: 10,
          children: const [
            _HeroTrustBadge(
              icon: Icons.schedule_rounded,
              label: 'Flexible Work',
            ),
            _HeroTrustBadge(
              icon: Icons.trending_up_rounded,
              label: 'Grow Your Earnings',
            ),
            _HeroTrustBadge(
              icon: Icons.verified_user_outlined,
              label: 'Safe & Trusted',
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onPressed;

  const _HeroButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.onPressed,
  });

  @override
  State<_HeroButton> createState() => _HeroButtonState();
}

class _HeroButtonState extends State<_HeroButton> {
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
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
          decoration: BoxDecoration(
            color: widget.isPrimary
                ? (_isHovered ? const Color(0xFF065FCC) : _primaryBlue)
                : (_isHovered ? const Color(0xFFF0F7FF) : Colors.white),
            borderRadius: BorderRadius.circular(999),
            border: widget.isPrimary
                ? null
                : Border.all(color: _primaryBlue, width: 1),
            boxShadow: widget.isPrimary && _isHovered
                ? const [
                    BoxShadow(
                      color: Color(0x470874F8),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ]
                : widget.isPrimary
                    ? const [
                        BoxShadow(
                          color: Color(0x330874F8),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ]
                    : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                size: 18,
                color: widget.isPrimary ? Colors.white : _primaryBlue,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: ReferralFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: widget.isPrimary ? Colors.white : const Color(0xFF071451),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroTrustBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroTrustBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: _primaryBlue, size: 22),
        const SizedBox(width: 6),
        Text(
          label,
          style: ReferralFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _deepNavy,
          ),
        ),
      ],
    );
  }
}

class _HeroVisual extends StatelessWidget {
  final bool isMobile;

  const _HeroVisual({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final size = isMobile ? 320.0 : 480.0;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: size, maxHeight: size),
        child: AspectRatio(
          aspectRatio: 1.0,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Pill Background
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFD6E9FD),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(220),
                      topRight: Radius.circular(220),
                      bottomLeft: Radius.circular(60),
                      bottomRight: Radius.circular(220),
                    ),
                  ),
                ),
              ),

              // Boy Image
              Positioned.fill(
                child: Image.asset(
                  'assets/images/referral_program_boy.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: Color(0xFFD6E9FD),
                  ),
                ),
              ),

              // Metric Card 1: Top Left - "Total Earnings"
              Positioned(
                left: isMobile ? 4 : -24,
                top: isMobile ? 24 : 44,
                child: _HeroMetricCard(
                  icon: Icons.account_balance_wallet_outlined,
                  small: 'Total Earnings',
                  value: r'$3,420',
                  detail: '↑ 24% this month',
                  isMobile: isMobile,
                ),
              ),

              // Metric Card 2: Bottom Right - "Jobs Completed"
              Positioned(
                right: isMobile ? -8 : -10,
                bottom: isMobile ? 36 : 56,
                child: _HeroMetricCard(
                  icon: Icons.workspace_premium_outlined,
                  small: 'Jobs Completed',
                  value: '12',
                  isMobile: isMobile,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroMetricCard extends StatelessWidget {
  final IconData icon;
  final String small;
  final String value;
  final String? detail;
  final bool isMobile;

  const _HeroMetricCard({
    required this.icon,
    required this.small,
    required this.value,
    this.detail,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 18,
        vertical: isMobile ? 9 : 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isMobile ? 13 : 16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2919466E),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isMobile ? 34 : 42,
            height: isMobile ? 34 : 42,
            decoration: BoxDecoration(
              color: _primaryBlue,
              borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: isMobile ? 18 : 22,
            ),
          ),
          SizedBox(width: isMobile ? 8 : 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                small,
                style: ReferralFonts.roboto(
                  fontSize: isMobile ? 11 : 13,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF596881),
                ),
              ),
              Text(
                value,
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 19 : 24,
                  fontWeight: FontWeight.w700,
                  color: _deepNavy,
                  height: 1.15,
                ),
              ),
              if (detail != null)
                Text(
                  detail!,
                  style: ReferralFonts.poppins(
                    fontSize: isMobile ? 10.5 : 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF17B85A),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
