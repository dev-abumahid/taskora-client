import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

/// Why Taskora Section (#p-about .why)
class AboutWhyTaskoraSection extends StatelessWidget {
  const AboutWhyTaskoraSection({super.key});

  static const _items = [
    (
      Icons.verified_user_rounded,
      'Safe & Reliable',
      'Verified users and secure payments',
    ),
    (
      Icons.bolt_rounded,
      'Flexible & Convenient',
      'Get help or find work on your schedule',
    ),
    (
      Icons.groups_rounded,
      'A Growing Community',
      'People helping people across different needs',
    ),
    (
      Icons.auto_awesome_rounded,
      'Built for You',
      'Simple, transparent and easy to use',
    ),
  ];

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
            child: Column(
            children: [
              // Header (.sec-h)
              Text(
                'WHY TASKORA',
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 13 : 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: isMobile ? 2.0 : 2.2,
                  color: const Color(0xFF0874F8),
                ),
              ),
              const SizedBox(height: 8),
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
                    TextSpan(text: 'A Better '),
                    TextSpan(
                      text: 'Task Experience',
                      style: TextStyle(color: Color(0xFF025FE0)),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isMobile ? 24 : 36),
              // 4 Cards Grid (.g)
              if (isMobile)
                Column(
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _buildCard(_items[0], isMobile: true)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildCard(_items[1], isMobile: true)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _buildCard(_items[2], isMobile: true)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildCard(_items[3], isMobile: true)),
                        ],
                      ),
                    ),
                  ],
                )
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _items.map((item) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: _buildCard(item, isMobile: false),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(
    (IconData, String, String) item, {
    required bool isMobile,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 14 : 24,
        vertical: isMobile ? 18 : 28,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCEBFC)),
        borderRadius: BorderRadius.circular(isMobile ? 18 : 22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F19466E),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Icon container (.b)
          Container(
            width: isMobile ? 46 : 60,
            height: isMobile ? 46 : 60,
            decoration: BoxDecoration(
              color: const Color(0xFF0874F8),
              borderRadius: BorderRadius.circular(isMobile ? 14 : 18),
            ),
            child: Center(
              child: Icon(
                item.$1,
                size: isMobile ? 19 : 24,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: isMobile ? 12 : 18),
          // Title
          Text(
            item.$2,
            textAlign: TextAlign.center,
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 15 : 20,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF041256),
              height: 1.25,
            ),
          ),
          SizedBox(height: isMobile ? 5 : 8),
          // Subtitle
          Text(
            item.$3,
            textAlign: TextAlign.center,
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 12.5 : 15,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF44526E),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
