import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

/// Built For Everyone Section (#p-about .who)
class AboutBuiltForEveryoneSection extends StatelessWidget {
  const AboutBuiltForEveryoneSection({super.key});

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
                'BUILT FOR EVERYONE',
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
                    TextSpan(text: 'One Platform. '),
                    TextSpan(
                      text: 'Two Ways to Grow.',
                      style: TextStyle(color: Color(0xFF025FE0)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Find the right help or turn your skills into opportunities.',
                textAlign: TextAlign.center,
                style: ReferralFonts.roboto(
                  fontSize: isMobile ? 15 : 17,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF52617C),
                  height: 1.5,
                ),
              ),
              SizedBox(height: isMobile ? 24 : 36),
              // The 2 wide cards (.g)
              if (isMobile)
                Column(
                  children: [
                    _buildCardA(context, isMobile: true),
                    const SizedBox(height: 16),
                    _buildCardB(context, isMobile: true),
                  ],
                )
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _buildCardA(context, isMobile: false)),
                      const SizedBox(width: 24),
                      Expanded(child: _buildCardB(context, isMobile: false)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardA(BuildContext context, {required bool isMobile}) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 20 : 36,
        isMobile ? 24 : 36,
        isMobile ? 20 : 36,
        isMobile ? 24 : 32,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8FF),
        border: Border.all(color: const Color(0xFFDCEBFC)),
        borderRadius: BorderRadius.circular(isMobile ? 22 : 28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon (.ic)
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A0F2F59),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: const Center(
              child: FaIcon(
                FontAwesomeIcons.user,
                size: 22,
                color: Color(0xFF0874F8),
              ),
            ),
          ),
          SizedBox(height: isMobile ? 16 : 22),
          // Small badge
          Text(
            'FOR SERVICE SEEKERS',
            style: ReferralFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
              color: const Color(0xFF0874F8),
            ),
          ),
          const SizedBox(height: 8),
          // Title
          Text(
            'Find the right help, fast',
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 22 : 26,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF041256),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          // Paragraph
          Text(
            'Post a task, compare provider bids and get everyday tasks, home jobs and more done with confidence.',
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 15 : 17,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF27365A),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          const Spacer(),
          // Button (.lk)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => context.go(AppRoutes.postTask),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 48,
                width: isMobile ? double.infinity : null,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFF0874F8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Post a Task',
                      style: ReferralFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardB(BuildContext context, {required bool isMobile}) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 20 : 36,
        isMobile ? 24 : 36,
        isMobile ? 20 : 36,
        isMobile ? 24 : 32,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF063781), Color(0xFF0758CF)],
        ),
        borderRadius: BorderRadius.circular(isMobile ? 22 : 28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3D063781),
            blurRadius: 34,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon (.ic)
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0x29FFFFFF), // rgba(255,255,255,.16)
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: FaIcon(
                FontAwesomeIcons.screwdriverWrench,
                size: 22,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: isMobile ? 16 : 22),
          // Small badge
          Text(
            'FOR SERVICE PROVIDERS',
            style: ReferralFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
              color: const Color(0xFF8CCBFF),
            ),
          ),
          const SizedBox(height: 8),
          // Title
          Text(
            'Turn your skills into opportunities',
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 22 : 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          // Paragraph
          Text(
            'Find tasks that match your skills and earn opportunities in your own time.',
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 15 : 17,
              fontWeight: FontWeight.w400,
              color: const Color(0xFFE3EEFF),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          const Spacer(),
          // Button (.lk)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => context.go(AppRoutes.becomeProvider),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 48,
                width: isMobile ? double.infinity : null,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Become a Provider',
                      style: ReferralFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0758CF),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: Color(0xFF0758CF),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
