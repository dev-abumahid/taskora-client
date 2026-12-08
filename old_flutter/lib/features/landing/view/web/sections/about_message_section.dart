import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

/// Message From Our Director Section (#p-about .msg)
class AboutMessageSection extends StatelessWidget {
  const AboutMessageSection({super.key});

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
            child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF1F8FF),
              borderRadius: BorderRadius.circular(isMobile ? 24 : 32),
            ),
            clipBehavior: Clip.antiAlias,
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildDirectorPhoto(isMobile: true),
                      _buildDirectorText(context, isMobile: true),
                    ],
                  )
                : IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 42,
                          child: _buildDirectorPhoto(isMobile: false),
                        ),
                        Expanded(
                          flex: 58,
                          child: _buildDirectorText(context, isMobile: false),
                        ),
                      ],
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDirectorPhoto({required bool isMobile}) {
    return SizedBox(
      height: isMobile ? 300 : double.infinity,
      width: double.infinity,
      child: Image.asset(
        'assets/images/about_page_bottom_image.png',
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
      ),
    );
  }

  Widget _buildDirectorText(BuildContext context, {required bool isMobile}) {
    return Padding(
      padding: EdgeInsets.all(isMobile ? 24 : 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Quote icon (.q)
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF0874F8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: FaIcon(
                FontAwesomeIcons.quoteLeft,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Heading
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: RichText(
              text: TextSpan(
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 28 : 38,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  letterSpacing: -0.5,
                  color: const Color(0xFF041256),
                ),
                children: const [
                  TextSpan(text: 'A Message from '),
                  TextSpan(
                    text: 'Our Director',
                    style: TextStyle(color: Color(0xFF0874F8)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Paragraph 1
          Text(
            'At Taskora, we believe in the power of people — whether you\'re looking for help or offering your skills, our goal is to make life easier, more connected, and more productive for everyone.',
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 15 : 16.5,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF27365A),
              height: 1.55,
            ),
          ),
          const SizedBox(height: 14),
          // Paragraph 2
          Text(
            'We\'re building a trusted and user-friendly marketplace where individuals, families and businesses can find the right support, and create new opportunities together.',
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 15 : 16.5,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF27365A),
              height: 1.55,
            ),
          ),
          const SizedBox(height: 14),
          // Paragraph 3
          Text(
            'Thank you for being part of our journey.',
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 15 : 16.5,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF27365A),
              height: 1.55,
            ),
          ),
          const SizedBox(height: 24),
          // Signature Block (.sg)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saif',
                style: ReferralFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                  color: const Color(0xFF0B3E9E),
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Saif',
                style: ReferralFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF071451),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Director, Taskora',
                style: ReferralFonts.roboto(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF44526E),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
