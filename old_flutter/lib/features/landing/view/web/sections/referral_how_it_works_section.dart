import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';
import '../referral_typography.dart';

class ReferralHowItWorksSection extends StatelessWidget {
  final PublicReferralProgramItem seeker;
  final PublicReferralProgramItem provider;

  const ReferralHowItWorksSection({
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
            left: isMobile ? 20 : 48,
            right: isMobile ? 20 : 48,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                children: [
                  _sectionHeader(isMobile: isMobile),
                  SizedBox(height: isMobile ? 28 : 44),
                  isMobile ? _mobileSteps() : _desktopSteps(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sectionHeader({required bool isMobile}) {
    return Column(
      children: [
        Text(
          'HOW IT WORKS',
          style: ReferralFonts.roboto(
            color: const Color(0xFF0874F8),
            fontSize: isMobile ? 13 : 15,
            fontWeight: FontWeight.w700,
            letterSpacing: isMobile ? 2.0 : 2.2,
          ),
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 28 : 38,
              fontWeight: FontWeight.w700,
              height: 1.15,
              letterSpacing: -0.5,
              color: const Color(0xFF041256),
            ),
            children: const [
              TextSpan(text: 'Your Referral '),
              TextSpan(
                text: 'Journey',
                style: TextStyle(color: Color(0xFF0874F8)),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Four simple steps from sign-up to rewards.',
          textAlign: TextAlign.center,
          style: ReferralFonts.roboto(
            color: const Color(0xFF52617C),
            fontSize: isMobile ? 15 : 17,
            height: 1.5,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _desktopSteps() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalW = constraints.maxWidth;
        const gap = 22.0;
        final cardW = (totalW - 3 * gap) / 4;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _stepCardDesktop(
                      number: '01',
                      icon: Icons.person_add_alt_1,
                      title: 'Sign Up',
                      normalText:
                          'Create your Seeker or Provider account. Once registered, you can share your unique referral link straight away. ',
                      boldText: 'No reward yet.',
                    ),
                  ),
                  const SizedBox(width: gap),
                  Expanded(
                    child: _stepCardDesktop(
                      number: '02',
                      icon: Icons.link,
                      title: 'Reach \$200',
                      normalText:
                          'Spend (Seekers) or complete (Providers) \$200+ in eligible tasks, across one or more tasks. Each task must be worth at least \$30.',
                    ),
                  ),
                  const SizedBox(width: gap),
                  Expanded(
                    child: _stepCardDesktop(
                      number: '03',
                      icon: Icons.card_giftcard,
                      title: 'Earn Your Reward',
                      normalText:
                          'Once you reach \$200, you get your \$${seeker.registrationReward.toInt()} Welcome Credit (Seekers) or \$${provider.registrationReward.toInt()} Registration Bonus (Providers), paid after ${provider.holdingPeriodDays} days, subject to verification.',
                    ),
                  ),
                  const SizedBox(width: gap),
                  Expanded(
                    child: _stepCardDesktop(
                      number: '04',
                      icon: Icons.share,
                      title: 'Referral Reward',
                      normalText:
                          'When a friend you referred also completes \$200 in eligible tasks, you earn \$${seeker.referralReward.toInt()} (Seekers) or \$${provider.referralReward.toInt()} (Providers) for each successful referral.',
                    ),
                  ),
                ],
              ),
            ),
            // Arrow 1: between card 1 and 2
            Positioned(
              left: cardW + gap / 2 - 16,
              top: 0,
              bottom: 0,
              child: Center(child: _arrowCircleDesktop()),
            ),
            // Arrow 2: between card 2 and 3
            Positioned(
              left: 2 * cardW + 1.5 * gap - 16,
              top: 0,
              bottom: 0,
              child: Center(child: _arrowCircleDesktop()),
            ),
            // Arrow 3: between card 3 and 4
            Positioned(
              left: 3 * cardW + 2.5 * gap - 16,
              top: 0,
              bottom: 0,
              child: Center(child: _arrowCircleDesktop()),
            ),
          ],
        );
      },
    );
  }

  Widget _arrowCircleDesktop() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFCFE0F4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F19466E),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(
        Icons.arrow_forward,
        color: Color(0xFF0874F8),
        size: 18,
      ),
    );
  }

  Widget _mobileSteps() {
    return Column(
      children: [
        _stepCardMobile(
          number: '01',
          icon: Icons.person_add_alt_1,
          title: 'Sign Up',
          normalText:
              'Create your Seeker or Provider account. Once registered, you can share your unique referral link straight away. ',
          boldText: 'No reward yet.',
          isLast: false,
        ),
        _arrowConnectorMobile(),
        _stepCardMobile(
          number: '02',
          icon: Icons.link,
          title: 'Reach \$200',
          normalText:
              'Spend (Seekers) or complete (Providers) \$200+ in eligible tasks, across one or more tasks. Each task must be worth at least \$30.',
          isLast: false,
        ),
        _arrowConnectorMobile(),
        _stepCardMobile(
          number: '03',
          icon: Icons.card_giftcard,
          title: 'Earn Your Reward',
          normalText:
              'Once you reach \$200, you get your \$${seeker.registrationReward.toInt()} Welcome Credit (Seekers) or \$${provider.registrationReward.toInt()} Registration Bonus (Providers), paid after ${provider.holdingPeriodDays} days, subject to verification.',
          isLast: false,
        ),
        _arrowConnectorMobile(),
        _stepCardMobile(
          number: '04',
          icon: Icons.share,
          title: 'Referral Reward',
          normalText:
              'When a friend you referred also completes \$200 in eligible tasks, you earn \$${seeker.referralReward.toInt()} (Seekers) or \$${provider.referralReward.toInt()} (Providers) for each successful referral.',
          isLast: true,
        ),
      ],
    );
  }

  Widget _stepCardDesktop({
    required String number,
    required IconData icon,
    required String title,
    required String normalText,
    String? boldText,
  }) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 290),
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDCEBFC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1206144E),
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Watermark number top right: #p-ref .stp .nm
          Positioned(
            right: 0,
            top: -12,
            child: Text(
              number,
              style: ReferralFonts.poppins(
                fontSize: 44,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFE3F0FF),
                height: 1.0,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFF0874F8),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(icon, color: Colors.white, size: 27),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: ReferralFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF041256),
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  style: ReferralFonts.roboto(
                    fontSize: 15,
                    height: 1.55,
                    color: const Color(0xFF44526E),
                    fontWeight: FontWeight.w400,
                  ),
                  children: [
                    TextSpan(text: normalText),
                    if (boldText != null)
                      TextSpan(
                        text: boldText,
                        style: const TextStyle(
                          color: Color(0xFF0874F8),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepCardMobile({
    required String number,
    required IconData icon,
    required String title,
    required String normalText,
    String? boldText,
    required bool isLast,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDCEBFC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1206144E),
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 0,
            top: -4,
            child: Text(
              number,
              style: ReferralFonts.poppins(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFE3F0FF),
                height: 1.0,
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFF0874F8),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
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
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        style: ReferralFonts.roboto(
                          fontSize: 14,
                          height: 1.55,
                          color: const Color(0xFF44526E),
                          fontWeight: FontWeight.w400,
                        ),
                        children: [
                          TextSpan(text: normalText),
                          if (boldText != null)
                            TextSpan(
                              text: boldText,
                              style: const TextStyle(
                                color: Color(0xFF0874F8),
                                fontWeight: FontWeight.w700,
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
        ],
      ),
    );
  }

  Widget _arrowConnectorMobile() {
    return Container(
      height: 34,
      alignment: Alignment.center,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFCFE0F4)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F19466E),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: const Icon(
          Icons.arrow_downward,
          color: Color(0xFF0874F8),
          size: 16,
        ),
      ),
    );
  }
}
