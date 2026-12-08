import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';
import '../referral_typography.dart';

class ReferralSummarySection extends StatelessWidget {
  final PublicReferralProgramItem seeker;
  final PublicReferralProgramItem provider;

  const ReferralSummarySection({
    super.key,
    this.seeker = const PublicReferralProgramItem(
      program: 'seeker',
      registrationReward: 15,
      referralReward: 10,
      minimumTaskAmount: 100,
      holdingPeriodDays: 3,
    ),
    this.provider = const PublicReferralProgramItem(
      program: 'provider',
      registrationReward: 25,
      referralReward: 15,
      minimumTaskAmount: 100,
      holdingPeriodDays: 7,
    ),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth <= 750;
        return Container(
          width: double.infinity,
          padding: EdgeInsets.only(
            top: isMobile ? 44 : 84,
            bottom: isMobile ? 44 : 84,
            left: isMobile ? 20 : 48,
            right: isMobile ? 20 : 48,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                children: [
                  isMobile
                      ? _mobileSummary()
                      : _desktopSummary(),
                  SizedBox(height: isMobile ? 44 : 84),
                  _ReferralCta(
                    isMobile: isMobile,
                    onPressed: () => context.go(AppRoutes.signup),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _desktopSummary() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _RewardSummaryCard(
              isMobile: false,
              seeker: seeker,
              provider: provider,
            ),
          ),
          const SizedBox(width: 26),
          Expanded(
            child: _KeyRulesCard(
              isMobile: false,
              provider: provider,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mobileSummary() {
    return Column(
      children: [
        _RewardSummaryCard(
          isMobile: true,
          seeker: seeker,
          provider: provider,
        ),
        const SizedBox(height: 18),
        _KeyRulesCard(
          isMobile: true,
          provider: provider,
        ),
      ],
    );
  }
}

class _RewardSummaryCard extends StatelessWidget {
  final bool isMobile;
  final PublicReferralProgramItem seeker;
  final PublicReferralProgramItem provider;

  const _RewardSummaryCard({
    required this.isMobile,
    required this.seeker,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 18 : 28,
        isMobile ? 22 : 28,
        isMobile ? 18 : 28,
        isMobile ? 24 : 30,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF6FF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDCEBFC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reward Summary',
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 22 : 26,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF041256),
            ),
          ),
          const SizedBox(height: 16),
          _summaryRow(
            icon: Icons.people_outline,
            title: 'Service Seeker',
            details:
                '\$${seeker.registrationReward.toInt()} welcome credit (after \$200+ spend)\n\$${seeker.referralReward.toInt()} per successful referral',
          ),
          const SizedBox(height: 16),
          _summaryRow(
            icon: Icons.business_center_outlined,
            title: 'Service Provider',
            details:
                '\$${provider.registrationReward.toInt()} registration bonus (after \$200+ jobs)\n\$${provider.referralReward.toInt()} per successful referral',
          ),
          const SizedBox(height: 16),
          // Info notice box: #p-ref .nt
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFDDEBFF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  color: Color(0xFF0874F8),
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Registration alone does not earn the reward. ',
                          style: ReferralFonts.roboto(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF041256),
                            height: 1.55,
                          ),
                        ),
                        TextSpan(
                          text:
                              'Complete \$200 in eligible jobs to unlock it. Rewards are paid after ${provider.holdingPeriodDays} days, subject to verification.',
                          style: ReferralFonts.roboto(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF1E2C4A),
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow({
    required IconData icon,
    required String title,
    required String details,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCEBFC)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFF0874F8),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: Colors.white, size: 23),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ReferralFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF041256),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  details,
                  style: ReferralFonts.roboto(
                    fontSize: 15,
                    color: const Color(0xFF44526E),
                    height: 1.55,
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

class _KeyRulesCard extends StatelessWidget {
  final bool isMobile;
  final PublicReferralProgramItem provider;

  const _KeyRulesCard({
    required this.isMobile,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 18 : 28,
        isMobile ? 22 : 28,
        isMobile ? 18 : 28,
        isMobile ? 24 : 30,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDCEBFC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1406144E),
            blurRadius: 26,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Key Rules',
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 22 : 26,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF041256),
            ),
          ),
          const SizedBox(height: 10),
          _ruleItem(Icons.check_circle_outline, 'Unlock your referral link upon registration.'),
          _ruleItem(Icons.check_circle_outline, 'Rewards become available ${provider.holdingPeriodDays} days after successful completion.'),
          _ruleItem(Icons.check_circle_outline, 'Eligible tasks must be completed and worth at least \$30 each.'),
          _ruleItem(Icons.check_circle_outline, 'Referrals must complete \$200 in eligible tasks to unlock rewards.'),
          _ruleItem(Icons.block, 'No self-referrals.'),
          _ruleItem(Icons.block, 'No rewards for accounts with suspicious or matching identifiers (same payment method, device or identity).'),
          _ruleItem(Icons.verified_user_outlined, 'Rewards are subject to verification, risk checks and a ${provider.holdingPeriodDays}-day hold.'),
          _ruleItem(Icons.all_inclusive, "Unlimited referrals, subject to Taskora's reward and anti-abuse rules.", isLast: true),
        ],
      ),
    );
  }

  Widget _ruleItem(IconData icon, String text, {bool isLast = false}) {
    return Container(
      padding: EdgeInsets.only(
        top: isMobile ? 10 : 13,
        bottom: isLast ? 0 : (isMobile ? 10 : 13),
      ),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFE3EDF9), width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF0874F8), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: ReferralFonts.roboto(
                fontSize: isMobile ? 14 : 16,
                color: const Color(0xFF1E2C4A),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferralCta extends StatelessWidget {
  final bool isMobile;
  final VoidCallback onPressed;

  const _ReferralCta({
    required this.isMobile,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF063781), Color(0xFF0758CF)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40063781),
            blurRadius: 32,
            offset: Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background watermark gift icon: #p-ref .rcta .deco
          Positioned(
            right: isMobile ? -20 : -30,
            bottom: isMobile ? -40 : -60,
            child: Icon(
              Icons.card_giftcard,
              size: isMobile ? 160 : 230,
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 22 : 52,
              vertical: isMobile ? 28 : 44,
            ),
            child: isMobile ? _mobileContent() : _desktopContent(),
          ),
        ],
      ),
    );
  }

  Widget _desktopContent() {
    return Row(
      children: [
        // Gift Icon Container: #p-ref .rcta .gi
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.card_giftcard,
            color: Color(0xFF0874F8),
            size: 38,
          ),
        ),
        const SizedBox(width: 28),
        // Title & description: #p-ref .rcta .t
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  style: ReferralFonts.poppins(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.15,
                    letterSpacing: -0.5,
                  ),
                  children: const [
                    TextSpan(text: 'Start Referring '),
                    TextSpan(
                      text: 'Today!',
                      style: TextStyle(color: Color(0xFF8CCBFF)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Reach \$200 to unlock Welcome Credit, invite friends and family, and earn rewards!',
                style: ReferralFonts.roboto(
                  fontSize: 17,
                  color: const Color(0xFFE3EEFF),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        // Hover button: #p-ref .rcta .go:hover{transform:translateY(-2px)}
        _CtaHoverButton(
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_forward, color: Color(0xFF0874F8), size: 18),
                const SizedBox(width: 8),
                Text(
                  'Share Your Referral Link',
                  style: ReferralFonts.roboto(
                    color: const Color(0xFF0874F8),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _mobileContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.card_giftcard,
            color: Color(0xFF0874F8),
            size: 30,
          ),
        ),
        const SizedBox(height: 18),
        Text.rich(
          TextSpan(
            style: ReferralFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.2,
              letterSpacing: -0.5,
            ),
            children: const [
              TextSpan(text: 'Start Referring '),
              TextSpan(
                text: 'Today!',
                style: TextStyle(color: Color(0xFF8CCBFF)),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Reach \$200 to unlock Welcome Credit, invite friends and family, and earn rewards!',
          textAlign: TextAlign.center,
          style: ReferralFonts.roboto(
            fontSize: 14.5,
            color: const Color(0xFFE3EEFF),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: _CtaHoverButton(
            onTap: onPressed,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.arrow_forward, color: Color(0xFF0874F8), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Share Your Referral Link',
                    style: ReferralFonts.roboto(
                      color: const Color(0xFF0874F8),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CtaHoverButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _CtaHoverButton({required this.child, required this.onTap});

  @override
  State<_CtaHoverButton> createState() => _CtaHoverButtonState();
}

class _CtaHoverButtonState extends State<_CtaHoverButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedSlide(
          offset: _hovered ? const Offset(0, -0.05) : Offset.zero,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}
