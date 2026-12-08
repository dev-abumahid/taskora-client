import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';
import '../referral_typography.dart';

class ReferralExamplesSection extends StatelessWidget {
  final PublicReferralProgramItem seeker;
  final PublicReferralProgramItem provider;

  const ReferralExamplesSection({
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
                  SizedBox(height: isMobile ? 26 : 40),
                  isMobile ? _mobileCards() : _desktopCards(),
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
          'SEE IT IN ACTION',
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
              TextSpan(text: 'Referral '),
              TextSpan(
                text: 'Examples',
                style: TextStyle(color: Color(0xFF0874F8)),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _desktopCards() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _ExampleCard(
              label: 'Seeker Example',
              labelIcon: Icons.person_outline,
              personName: 'Michelle',
              personType: '(Seeker)',
              personLetter: 'M',
              referredName: 'Charlotte',
              referredType: '(Referred Seeker)',
              referredLetter: 'C',
              isMobile: false,
              holdingDays: seeker.holdingPeriodDays,
              steps: [
                'Michelle spends \$200+ (Across any number of tasks)',
                'Gets \$${seeker.registrationReward.toInt()} welcome credit',
                'Refers Charlotte',
                'Charlotte completes \$200 in eligible tasks',
              ],
              result:
                  'Result: Michelle earns \$${seeker.referralReward.toInt()} referral reward',
            ),
          ),
          const SizedBox(width: 26),
          Expanded(
            child: _ExampleCard(
              label: 'Provider Example',
              labelIcon: Icons.business_center_outlined,
              personName: 'James',
              personType: '(Provider)',
              personLetter: 'J',
              referredName: 'Daniel',
              referredType: '(Referred Provider)',
              referredLetter: 'D',
              isMobile: false,
              holdingDays: provider.holdingPeriodDays,
              steps: [
                'James completes \$200+ in jobs (Across any number of tasks)',
                'Gets \$${provider.registrationReward.toInt()} registration bonus',
                'Refers Daniel',
                'Daniel completes a qualifying job',
              ],
              result:
                  'Result: James earns \$${provider.referralReward.toInt()} referral reward',
            ),
          ),
        ],
      ),
    );
  }

  Widget _mobileCards() {
    return Column(
      children: [
        _ExampleCard(
          label: 'Seeker Example',
          labelIcon: Icons.person_outline,
          personName: 'Michelle',
          personType: '(Seeker)',
          personLetter: 'M',
          referredName: 'Charlotte',
          referredType: '(Referred Seeker)',
          referredLetter: 'C',
          isMobile: true,
          holdingDays: seeker.holdingPeriodDays,
          steps: [
            'Michelle spends \$200+ (Across any number of tasks)',
            'Gets \$${seeker.registrationReward.toInt()} welcome credit',
            'Refers Charlotte',
            'Charlotte completes \$200 in eligible tasks',
          ],
          result:
              'Result: Michelle earns \$${seeker.referralReward.toInt()} referral reward',
        ),
        const SizedBox(height: 18),
        _ExampleCard(
          label: 'Provider Example',
          labelIcon: Icons.business_center_outlined,
          personName: 'James',
          personType: '(Provider)',
          personLetter: 'J',
          referredName: 'Daniel',
          referredType: '(Referred Provider)',
          referredLetter: 'D',
          isMobile: true,
          holdingDays: provider.holdingPeriodDays,
          steps: [
            'James completes \$200+ in jobs (Across any number of tasks)',
            'Gets \$${provider.registrationReward.toInt()} registration bonus',
            'Refers Daniel',
            'Daniel completes a qualifying job',
          ],
          result:
              'Result: James earns \$${provider.referralReward.toInt()} referral reward',
        ),
      ],
    );
  }
}

class _ExampleCard extends StatelessWidget {
  final String label;
  final IconData labelIcon;
  final String personName;
  final String personType;
  final String personLetter;
  final String referredName;
  final String referredType;
  final String referredLetter;
  final bool isMobile;
  final int holdingDays;
  final List<String> steps;
  final String result;

  const _ExampleCard({
    required this.label,
    required this.labelIcon,
    required this.personName,
    required this.personType,
    required this.personLetter,
    required this.referredName,
    required this.referredType,
    required this.referredLetter,
    required this.isMobile,
    required this.holdingDays,
    required this.steps,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 18 : 26),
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
          // Category pill: #p-ref .lbl
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF0874F8),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(labelIcon, color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: ReferralFonts.roboto(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // People Row: #p-ref .ppl
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _letterAvatar(
                name: personName,
                type: personType,
                letter: personLetter,
                isMobile: isMobile,
              ),
              SizedBox(width: isMobile ? 10 : 16),
              Container(
                margin: EdgeInsets.only(bottom: isMobile ? 20 : 26),
                width: isMobile ? 32 : 38,
                height: isMobile ? 32 : 38,
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF4FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward,
                  color: const Color(0xFF0874F8),
                  size: isMobile ? 16 : 20,
                ),
              ),
              SizedBox(width: isMobile ? 10 : 16),
              _letterAvatar(
                name: referredName,
                type: referredType,
                letter: referredLetter,
                isMobile: isMobile,
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Dashed Divider: #p-ref .dt
          Container(
            height: 1,
            width: double.infinity,
            color: const Color(0xFFC5D9F0),
          ),
          const SizedBox(height: 16),
          // Checklist steps: #p-ref .ck
          ...steps.map(
            (step) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: Color(0xFF0874F8),
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      step,
                      style: ReferralFonts.roboto(
                        fontSize: isMobile ? 15 : 16,
                        color: const Color(0xFF1E2C4A),
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Result Box: #p-ref .res
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 14 : 18,
              vertical: isMobile ? 14 : 16,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF063781), Color(0xFF0758CF)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x38063781),
                  blurRadius: 22,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.card_giftcard,
                    color: Color(0xFF0874F8),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    result,
                    style: ReferralFonts.roboto(
                      color: Colors.white,
                      fontSize: isMobile ? 15 : 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Note: #p-ref .nt2
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.schedule, color: Color(0xFF0874F8), size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Rewards are paid after $holdingDays days, subject to verification.',
                  style: ReferralFonts.roboto(
                    fontSize: 13.5,
                    color: const Color(0xFF52617C),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Pure HTML-matched avatar: gradient circle with single letter (NO Image!)
  Widget _letterAvatar({
    required String name,
    required String type,
    required String letter,
    required bool isMobile,
  }) {
    final avatarSize = isMobile ? 64.0 : 76.0;

    return SizedBox(
      width: isMobile ? 112 : 130,
      child: Column(
        children: [
          // Outer outline + inner white border + gradient circle: #p-ref .pp .av
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFCFE3FB), width: 2),
            ),
            padding: const EdgeInsets.all(2), // outline gap
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF063781), Color(0xFF0758CF)],
                ),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40063781),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                letter,
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 24 : 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            name,
            style: ReferralFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF041256),
            ),
          ),
          Text(
            type,
            style: ReferralFonts.roboto(
              fontSize: 13,
              color: const Color(0xFF52617C),
            ),
          ),
        ],
      ),
    );
  }
}
