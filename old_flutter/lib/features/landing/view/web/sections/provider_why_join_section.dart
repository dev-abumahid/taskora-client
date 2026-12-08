import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

const Color _primaryBlue = Color(0xFF0874F8);
const Color _darkNavy = Color(0xFF041256);
const Color _deepNavy = Color(0xFF06144E);

class ProviderWhyJoinSection extends StatelessWidget {
  const ProviderWhyJoinSection({super.key});

  static const _features = [
    (
      Icons.schedule_rounded,
      'Earn on Your Terms',
      'Choose the tasks you want and work when it suits you.',
    ),
    (
      Icons.search_rounded,
      'Find Real Opportunities',
      'Access a steady stream of local tasks across categories.',
    ),
    (
      Icons.verified_user_rounded,
      'Work with Confidence',
      'Secure payments and clear communication you can trust.',
    ),
    (
      Icons.trending_up_rounded,
      'Build Your Reputation',
      'Get reviews, grow your profile and attract more clients.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 1000;

    return Container(
      width: double.infinity,
      color: const Color(0xFFF4F9FF),
      margin: EdgeInsets.only(top: isMobile ? 40 : 44),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 48,
        vertical: isMobile ? 44 : 84,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _WhyVisual(isMobile: true),
                    const SizedBox(height: 28),
                    _buildContent(isMobile: true),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Expanded(
                      flex: 5,
                      child: _WhyVisual(isMobile: false),
                    ),
                    const SizedBox(width: 56),
                    Expanded(
                      flex: 6,
                      child: _buildContent(isMobile: false),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildContent({required bool isMobile}) {
    return Column(
      crossAxisAlignment:
          isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        // Section Header
        Text(
          'FOR PROVIDERS',
          style: ReferralFonts.poppins(
            fontSize: isMobile ? 13 : 15,
            fontWeight: FontWeight.w700,
            color: _primaryBlue,
            letterSpacing: isMobile ? 2.0 : 2.2,
          ),
        ),
        const SizedBox(height: 8),
        RichText(
          textAlign: isMobile ? TextAlign.center : TextAlign.left,
          text: TextSpan(
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 28 : 38,
              fontWeight: FontWeight.w700,
              color: _darkNavy,
              height: 1.15,
              letterSpacing: -0.5,
            ),
            children: const [
              TextSpan(text: 'Why Join '),
              TextSpan(
                text: 'Taskora?',
                style: TextStyle(color: _primaryBlue),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'More than just tasks — a better way to grow your skills and income.',
          textAlign: isMobile ? TextAlign.center : TextAlign.left,
          style: ReferralFonts.roboto(
            fontSize: isMobile ? 15 : 17,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF44526E),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 30),

        // 2x2 Feature Grid on Desktop, 1-col on Mobile
        if (isMobile)
          Column(
            children: _features
                .map((f) => Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _FeatureItem(
                        icon: f.$1,
                        title: f.$2,
                        subtitle: f.$3,
                        isMobile: true,
                      ),
                    ))
                .toList(),
          )
        else
          Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _FeatureItem(
                      icon: _features[0].$1,
                      title: _features[0].$2,
                      subtitle: _features[0].$3,
                      isMobile: false,
                    ),
                  ),
                  const SizedBox(width: 28),
                  Expanded(
                    child: _FeatureItem(
                      icon: _features[1].$1,
                      title: _features[1].$2,
                      subtitle: _features[1].$3,
                      isMobile: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _FeatureItem(
                      icon: _features[2].$1,
                      title: _features[2].$2,
                      subtitle: _features[2].$3,
                      isMobile: false,
                    ),
                  ),
                  const SizedBox(width: 28),
                  Expanded(
                    child: _FeatureItem(
                      icon: _features[3].$1,
                      title: _features[3].$2,
                      subtitle: _features[3].$3,
                      isMobile: false,
                    ),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

class _WhyVisual extends StatelessWidget {
  final bool isMobile;

  const _WhyVisual({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: isMobile ? 1.1 : 1.2,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1406144E),
              blurRadius: 26,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Visual Image - cover fills the container so no background color shows
              Positioned.fill(
                child: Image.asset(
                  'assets/images/become_proder_page_why_join_taskora_section_image.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (_, __, ___) => Image.asset(
                    'assets/images/woman using Taskora on her phone.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                ),
              ),

              // Floating "Task Completed!" Pill
              Positioned(
                left: 20,
                bottom: 20,
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(23),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x38112233),
                        blurRadius: 16,
                        offset: Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE8F9EE),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.check_rounded,
                            color: Color(0xFF16A34A),
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Task Completed!',
                        style: ReferralFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _deepNavy,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isMobile;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _primaryBlue,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Icon(
              icon,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 17 : 19,
                  fontWeight: FontWeight.w700,
                  color: _darkNavy,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: ReferralFonts.roboto(
                  fontSize: isMobile ? 14 : 15,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF44526E),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
