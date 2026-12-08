import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';
import '../referral_typography.dart';

class ReferralRewardsSection extends StatelessWidget {
  final PublicReferralProgramItem seeker;
  final PublicReferralProgramItem provider;

  const ReferralRewardsSection({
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
          'REWARDS',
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
              TextSpan(text: 'Rewards for '),
              TextSpan(
                text: 'Everyone',
                style: TextStyle(color: Color(0xFF0874F8)),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          "Whether you hire or work on Taskora, there's a reward waiting for you.",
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

  Widget _desktopCards() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        Expanded(
          child: _RewardCard(
            title: 'Seeker Rewards',
            label: 'For Service Seekers',
            labelIcon: Icons.person_outline,
            image: 'assets/images/referral_program_girl.png',
            isMobile: false,
            rewards: [
              (
                amount: '\$${seeker.registrationReward.toInt()}',
                title: 'Welcome Credit',
                subtitle: 'After reaching \$200+ in total spending',
              ),
              (
                amount: '\$${seeker.referralReward.toInt()}',
                title: 'per Successful Referral',
                subtitle: 'For each friend who completes \$200+ spend!',
              ),
            ],
          ),
        ),
        const SizedBox(width: 26),
        Expanded(
          child: _RewardCard(
            title: 'Provider Rewards',
            label: 'For Service Providers',
            labelIcon: Icons.business_center_outlined,
            image: 'assets/images/referral_program_boy.png',
            isMobile: false,
            rewards: [
              (
                amount: '\$${provider.registrationReward.toInt()}',
                title: 'Registration Bonus',
                subtitle: 'After completing \$200+ worth of jobs',
              ),
              (
                amount: '\$${provider.referralReward.toInt()}',
                title: 'per Successful Referral',
                subtitle: 'For each referred provider who completes \$200+',
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

  Widget _mobileCards() {
    return Column(
      children: [
        _RewardCard(
          title: 'Seeker Rewards',
          label: 'For Service Seekers',
          labelIcon: Icons.person_outline,
          image: 'assets/images/referral_program_girl.png',
          isMobile: true,
          rewards: [
            (
              amount: '\$${seeker.registrationReward.toInt()}',
              title: 'Welcome Credit',
              subtitle: 'After reaching \$200+ in total spending',
            ),
            (
              amount: '\$${seeker.referralReward.toInt()}',
              title: 'per Successful Referral',
              subtitle: 'For each friend who completes \$200+ spend!',
            ),
          ],
        ),
        const SizedBox(height: 18),
        _RewardCard(
          title: 'Provider Rewards',
          label: 'For Service Providers',
          labelIcon: Icons.business_center_outlined,
          image: 'assets/images/referral_program_boy.png',
          isMobile: true,
          rewards: [
            (
              amount: '\$${provider.registrationReward.toInt()}',
              title: 'Registration Bonus',
              subtitle: 'After completing \$200+ worth of jobs',
            ),
            (
              amount: '\$${provider.referralReward.toInt()}',
              title: 'per Successful Referral',
              subtitle: 'For each referred provider who completes \$200+',
            ),
          ],
        ),
      ],
  );
}
}

class _RewardCard extends StatelessWidget {
  final String title;
  final String label;
  final IconData labelIcon;
  final String image;
  final bool isMobile;
  final List<({String amount, String title, String subtitle})> rewards;

  const _RewardCard({
    required this.title,
    required this.label,
    required this.labelIcon,
    required this.image,
    required this.isMobile,
    required this.rewards,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top image header: #p-ref .rc .pi
          Container(
            height: isMobile ? 180 : 210,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE4F0FF), Color(0xFFCFE3FB)],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: isMobile ? 12 : 28,
                  bottom: 0,
                  top: isMobile ? 8 : 12,
                  child: Image.asset(
                    image,
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                  ),
                ),
                Positioned(
                  left: 18,
                  top: 18,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0874F8),
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x590874F8),
                          blurRadius: 14,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(labelIcon, color: Colors.white, size: 17),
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
                ),
              ],
            ),
          ),
          // Body content: #p-ref .rc .bd
          Padding(
            padding: EdgeInsets.fromLTRB(
              isMobile ? 18 : 26,
              isMobile ? 20 : 24,
              isMobile ? 18 : 26,
              isMobile ? 22 : 26,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ReferralFonts.poppins(
                    fontSize: isMobile ? 24 : 28,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF041256),
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 16),
                ...rewards.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Container(
                      padding: EdgeInsets.all(isMobile ? 12 : 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F8FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFDCEBFC)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            constraints: BoxConstraints(
                              minWidth: isMobile ? 64 : 78,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 6 : 8,
                              vertical: isMobile ? 10 : 12,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF063781), Color(0xFF0758CF)],
                              ),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              r.amount,
                              style: ReferralFonts.poppins(
                                fontSize: isMobile ? 23 : 28,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.0,
                              ),
                            ),
                          ),
                          SizedBox(width: isMobile ? 12 : 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.title,
                                  style: ReferralFonts.roboto(
                                    fontSize: isMobile ? 16 : 17,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF041256),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  r.subtitle,
                                  style: ReferralFonts.roboto(
                                    fontSize: isMobile ? 13.5 : 14.5,
                                    color: const Color(0xFF44526E),
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
}
