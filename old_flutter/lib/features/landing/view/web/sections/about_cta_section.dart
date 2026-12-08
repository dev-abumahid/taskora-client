import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

/// About CTA Section (#p-about .cta)
class AboutCtaSection extends StatelessWidget {
  const AboutCtaSection({super.key});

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
            padding: EdgeInsets.only(
              top: isMobile ? 44 : 84,
              bottom: isMobile ? 36 : 72,
            ),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF063781), Color(0xFF0758CF)],
                ),
                borderRadius: BorderRadius.circular(isMobile ? 24 : 28),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x38063781),
                    blurRadius: 36,
                    offset: Offset(0, 16),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: isMobile
                  ? _buildMobileLayout(context)
                  : _buildDesktopLayout(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 168),
      child: Stack(
        alignment: Alignment.centerLeft,
      children: [
        // Background photo masked on the right side (.pic)
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          width: 576,
          child: ShaderMask(
            shaderCallback: (bounds) {
              return const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Colors.transparent, Colors.black],
                stops: [0.0, 0.42],
              ).createShader(bounds);
            },
            blendMode: BlendMode.dstIn,
            child: Image.asset(
              'assets/images/about_cta_image.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
            ),
          ),
        ),

        // Slanted quote sticker on top right (.qq)
        Positioned(
          right: 34,
          top: 22,
          child: Transform.rotate(
            angle: -6 * math.pi / 180,
            alignment: Alignment.topLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'More skills.\nMore opportunities.\nTogether.',
                  style: ReferralFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                    color: Colors.white,
                    height: 1.1,
                  ).copyWith(
                    shadows: const [
                      Shadow(
                        color: Color(0x73063781),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                CustomPaint(
                  size: const Size(140, 8),
                  painter: _UnderlineCurvePainter(color: Colors.white),
                ),
              ],
            ),
          ),
        ),

        // Left text content (.tx)
        Padding(
          padding: const EdgeInsets.fromLTRB(56, 36, 400, 36),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                RichText(
                  text: TextSpan(
                    style: ReferralFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                    children: const [
                      TextSpan(text: 'Be Part of the '),
                      TextSpan(
                        text: 'Taskora Community',
                        style: TextStyle(color: Color(0xFF8CCBFF)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Post a task, find the right help, or offer your own skills today — and experience a simpler way to get things done.',
                  style: ReferralFonts.roboto(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFE3EEFF),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                _JoinButton(
                  fontSize: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  onTap: () => context.go(AppRoutes.howItWorks),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Content
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: ReferralFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    letterSpacing: -0.5,
                    color: Colors.white,
                  ),
                  children: const [
                    TextSpan(text: 'Be Part of the\n'),
                    TextSpan(
                      text: 'Taskora Community',
                      style: TextStyle(color: Color(0xFF8CCBFF)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Post a task, find the right help, or offer your own skills today — and experience a simpler way to get things done.',
                style: ReferralFonts.roboto(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFE3EEFF),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              _JoinButton(
                fontSize: 15,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                onTap: () => context.go(AppRoutes.howItWorks),
              ),
            ],
          ),
        ),

        // Photo with quote at bottom
        SizedBox(
          height: 180,
          child: Stack(
            children: [
              Positioned.fill(
                child: ShaderMask(
                  shaderCallback: (bounds) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black],
                      stops: [0.0, 0.40],
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.dstIn,
                  child: Image.asset(
                    'assets/images/about_cta_image.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                  ),
                ),
              ),
              Positioned(
                right: 18,
                bottom: 16,
                child: Transform.rotate(
                  angle: -6 * math.pi / 180,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'More skills.\nMore opportunities.\nTogether.',
                        style: ReferralFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.italic,
                          color: Colors.white,
                          height: 1.1,
                        ).copyWith(
                          shadows: const [
                            Shadow(
                              color: Color(0x73063781),
                              blurRadius: 10,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      CustomPaint(
                        size: const Size(110, 6),
                        painter: _UnderlineCurvePainter(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _JoinButton extends StatefulWidget {
  final double fontSize;
  final EdgeInsets padding;
  final VoidCallback onTap;

  const _JoinButton({
    required this.fontSize,
    required this.padding,
    required this.onTap,
  });

  @override
  State<_JoinButton> createState() => _JoinButtonState();
}

class _JoinButtonState extends State<_JoinButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
          decoration: BoxDecoration(
            color: _isHovered ? const Color(0xFFF0F5FF) : Colors.white,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _isHovered ? 0.22 : 0.14),
                blurRadius: _isHovered ? 16 : 10,
                offset: Offset(0, _isHovered ? 6 : 4),
              ),
            ],
          ),
          padding: widget.padding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Join Taskora Today',
                style: ReferralFonts.roboto(
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0758CF),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: Color(0xFF0758CF),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnderlineCurvePainter extends CustomPainter {
  final Color color;

  _UnderlineCurvePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, size.height * 0.4);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height,
      size.width,
      size.height * 0.2,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
