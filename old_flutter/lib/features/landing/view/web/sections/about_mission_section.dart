import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

/// Our Mission Section (#p-about .mis)
class AboutMissionSection extends StatelessWidget {
  const AboutMissionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    final hpad = isMobile ? 16.0 : 48.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hpad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.only(top: isMobile ? 44 : 84),
            child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildText(context, isMobile: true),
                    const SizedBox(height: 24),
                    _buildCards(context, isMobile: true),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 42,
                      child: _buildText(context, isMobile: false),
                    ),
                    const SizedBox(width: 64),
                    Expanded(
                      flex: 58,
                      child: _buildCards(context, isMobile: false),
                    ),
                  ],
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildText(BuildContext context, {required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Eyebrow
        Text(
          'OUR MISSION',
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
          text: TextSpan(
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 28 : 38,
              fontWeight: FontWeight.w700,
              height: 1.15,
              letterSpacing: -0.5,
              color: const Color(0xFF041256),
            ),
            children: [
              const TextSpan(text: 'Make Everyday '),
              TextSpan(
                text: isMobile ? 'Tasks Easier' : 'Tasks\nEasier',
                style: const TextStyle(color: Color(0xFF025FE0)),
              ),
            ],
          ),
        ),
        SizedBox(height: isMobile ? 8 : 14),
        // Subtitle
        Text(
          'To create a simple, safe and flexible platform where people can find the right help, get tasks done, and earn opportunities in their own time.',
          style: ReferralFonts.roboto(
            fontSize: isMobile ? 15 : 17,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF27365A),
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _buildCards(BuildContext context, {required bool isMobile}) {
    const items = [
      (
        Icons.auto_awesome_rounded,
        'Simple',
        'Easy to post, bid and hire.',
      ),
      (
        Icons.verified_user_rounded,
        'Safe',
        'Verified users and secure payments.',
      ),
      (
        Icons.schedule_rounded,
        'Flexible',
        'Get help or find work on your schedule.',
      ),
    ];

    if (isMobile) {
      return Column(
        children: items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F9FF),
                border: Border.all(color: const Color(0xFFDCEBFC)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0874F8),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Icon(
                        item.$1,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$2,
                          style: ReferralFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF041256),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.$3,
                          style: ReferralFonts.roboto(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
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
          );
        }).toList(),
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildDesktopCard(items[0])),
          const SizedBox(width: 16),
          Expanded(child: _buildDesktopCard(items[1])),
          const SizedBox(width: 16),
          Expanded(child: _buildDesktopCard(items[2])),
        ],
      ),
    );
  }

  Widget _buildDesktopCard((IconData, String, String) item) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 24,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F9FF),
        border: Border.all(color: const Color(0xFFDCEBFC)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF0874F8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Icon(
                item.$1,
                size: 22,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            item.$2,
            textAlign: TextAlign.center,
            style: ReferralFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF041256),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.$3,
            textAlign: TextAlign.center,
            style: ReferralFonts.roboto(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF44526E),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
