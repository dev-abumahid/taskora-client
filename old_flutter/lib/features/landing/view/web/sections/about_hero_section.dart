import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

/// About Hero Section (#p-about .hero)
class AboutHeroSection extends StatelessWidget {
  const AboutHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    final hpad = isMobile ? 16.0 : 48.0;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-0.9, -0.3),
          end: Alignment(0.9, 0.3),
          colors: [Color(0xFFF1F8FF), Color(0xFFE4F0FF)],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Decorative background circle 1 (top-right)
          Positioned(
            right: -120,
            top: -160,
            width: 520,
            height: 520,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0x120874F8), // rgba(8,116,248,.07)
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Decorative background circle 2 (bottom-left)
          Positioned(
            left: -90,
            bottom: -140,
            width: 340,
            height: 340,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0x0F0874F8), // rgba(8,116,248,.06)
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Content (.in)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hpad),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: isMobile ? 20 : 56,
                    bottom: isMobile ? 56 : 76,
                  ),
                  child: isMobile
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildRightImage(context, isMobile: true),
                            const SizedBox(height: 30),
                            _buildLeftContent(context, isMobile: true),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 105,
                              child: _buildLeftContent(context, isMobile: false),
                            ),
                            const SizedBox(width: 56),
                            Expanded(
                              flex: 100,
                              child: _buildRightImage(context, isMobile: false),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftContent(BuildContext context, {required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pill: ABOUT Taskora (.pillx)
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
                  color: const Color(0xFF0874F8),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'ABOUT',
                  style: ReferralFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Taskora',
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 13 : 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0874F8),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isMobile ? 16 : 20),
        // Heading h1
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A Smarter Way to',
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 38 : 58,
                  fontWeight: FontWeight.w700,
                  height: 1.08,
                  letterSpacing: isMobile ? -1 : -2,
                  color: const Color(0xFF041256),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'Get Things ',
                    style: ReferralFonts.poppins(
                      fontSize: isMobile ? 38 : 58,
                      fontWeight: FontWeight.w700,
                      height: 1.08,
                      letterSpacing: isMobile ? -1 : -2,
                      color: const Color(0xFF041256),
                    ),
                  ),
                  _DoneWordWithCurvedUnderline(
                    fontSize: isMobile ? 38 : 58,
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: isMobile ? 14 : 22),
        // Subtitle p
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isMobile ? double.infinity : 540,
          ),
          child: Text(
            'Taskora is a trusted task marketplace that connects people who need help with reliable, skilled providers — for everyday tasks, home jobs and more.',
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 16 : 18,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF27365A),
              height: 1.55,
            ),
          ),
        ),
        SizedBox(height: isMobile ? 22 : 28),
        // Action buttons (.btns)
        if (isMobile)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildPostTaskButton(context, isFullWidth: true),
              const SizedBox(height: 12),
              _buildBecomeProviderButton(context, isFullWidth: true),
            ],
          )
        else
          Row(
            children: [
              _buildPostTaskButton(context, isFullWidth: false),
              const SizedBox(width: 16),
              _buildBecomeProviderButton(context, isFullWidth: false),
            ],
          ),
        SizedBox(height: isMobile ? 22 : 30),
        // 3 Trust features (.feat)
        Row(
          mainAxisAlignment: isMobile
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.start,
          children: [
            _buildFeatureItem(
              icon: Icons.groups_rounded,
              label: 'Real People',
              isMobile: isMobile,
            ),
            if (!isMobile) const SizedBox(width: 26),
            _buildFeatureItem(
              icon: Icons.verified_user_rounded,
              label: 'Trusted & Secure',
              isMobile: isMobile,
            ),
            if (!isMobile) const SizedBox(width: 26),
            _buildFeatureItem(
              icon: Icons.bolt_rounded,
              label: 'Everyday Tasks',
              isMobile: isMobile,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPostTaskButton(BuildContext context, {required bool isFullWidth}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.go(AppRoutes.postTask),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 50,
          width: isFullWidth ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 26),
          decoration: BoxDecoration(
            color: const Color(0xFF0874F8),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4D0874F8),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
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
    );
  }

  Widget _buildBecomeProviderButton(
    BuildContext context, {
    required bool isFullWidth,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.go(AppRoutes.becomeProvider),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 50,
          width: isFullWidth ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 26),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFF0874F8), width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            'Become a Provider',
            style: ReferralFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0874F8),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String label,
    required bool isMobile,
  }) {
    final iconBox = Container(
      width: isMobile ? 48 : 42,
      height: isMobile ? 48 : 42,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A19466E),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          icon,
          size: isMobile ? 19 : 18,
          color: const Color(0xFF0874F8),
        ),
      ),
    );

    if (isMobile) {
      return Expanded(
        child: Column(
          children: [
            iconBox,
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: ReferralFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF071451),
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        iconBox,
        const SizedBox(width: 10),
        Text(
          label,
          style: ReferralFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF071451),
          ),
        ),
      ],
    );
  }

  Widget _buildRightImage(BuildContext context, {required bool isMobile}) {
    return SizedBox(
      height: isMobile ? 320 : 460,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Main photo
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(isMobile ? 20 : 28),
              child: Image.asset(
                isMobile
                    ? 'assets/images/about_us_oage_mobile_view.png'
                    : 'assets/images/about_us_page_image.png',
                fit: BoxFit.contain,
                alignment: isMobile ? Alignment.center : Alignment.centerRight,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/images/about_us_oage_mobile_view.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                ),
              ),
            ),
          ),
          // Floating badge A (.fcard.a: Secure payments)
          Positioned(
            right: isMobile ? 6 : -10,
            top: isMobile ? 70 : 100,
            child: _buildFloatingBadge(
              icon: Icons.verified_user_rounded,
              iconBg: const Color(0xFFEAF3FF),
              iconColor: const Color(0xFF0874F8),
              label: 'Secure payments',
              isMobile: isMobile,
            ),
          ),
          // Floating badge B (.fcard.b: Tasks done right)
          Positioned(
            left: isMobile ? 6 : 10,
            bottom: isMobile ? 20 : 40,
            child: _buildFloatingBadge(
              icon: Icons.check_circle_rounded,
              iconBg: const Color(0xFFE3F7EA),
              iconColor: const Color(0xFF17A34A),
              label: 'Tasks done right',
              isMobile: isMobile,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingBadge({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required bool isMobile,
  }) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 8 : 10,
        isMobile ? 8 : 10,
        isMobile ? 12 : 16,
        isMobile ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x290F2F59),
            blurRadius: 30,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isMobile ? 28 : 34,
            height: isMobile ? 28 : 34,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                icon,
                size: isMobile ? 13 : 15,
                color: iconColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 12 : 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF06144F),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoneWordWithCurvedUnderline extends StatelessWidget {
  final double fontSize;

  const _DoneWordWithCurvedUnderline({required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Done',
          style: ReferralFonts.poppins(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            height: 1.08,
            letterSpacing: -1.5,
            color: const Color(0xFF0874F8),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -2),
          child: CustomPaint(
            size: Size(fontSize * 2.3, 8),
            painter: _SmileCurvePainter(color: const Color(0xFF0874F8)),
          ),
        ),
      ],
    );
  }
}

class _SmileCurvePainter extends CustomPainter {
  final Color color;

  _SmileCurvePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // Starts at top-left, curves down in center, curves up at top-right
    path.moveTo(2, size.height * 0.15);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.95,
      size.width - 2,
      size.height * 0.15,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
