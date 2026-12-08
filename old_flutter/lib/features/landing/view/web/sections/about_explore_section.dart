import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

/// Keep Exploring Section (#p-about .exp)
class AboutExploreSection extends StatelessWidget {
  const AboutExploreSection({super.key});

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
                  'KEEP EXPLORING',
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
                      TextSpan(text: 'Learn More '),
                      TextSpan(
                        text: 'About Taskora',
                        style: TextStyle(color: Color(0xFF025FE0)),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: isMobile ? 24 : 36),

                // Cards (.g)
                if (isMobile)
                  Column(
                    children: const [
                      _ExploreCard(
                        icon: Icons.alt_route_rounded,
                        title: 'How It Works',
                        subtitle: 'Five simple steps from post to done',
                        route: AppRoutes.howItWorks,
                        isMobile: true,
                      ),
                      SizedBox(height: 12),
                      _ExploreCard(
                        icon: Icons.help_outline_rounded,
                        title: 'FAQ',
                        subtitle: 'Answers to common questions',
                        route: AppRoutes.faq,
                        isMobile: true,
                      ),
                      SizedBox(height: 12),
                      _ExploreCard(
                        icon: Icons.article_outlined,
                        title: 'Blog',
                        subtitle: 'Tips, stories and more',
                        route: AppRoutes.blog,
                        isMobile: true,
                      ),
                    ],
                  )
                else
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: const [
                        Expanded(
                          child: _ExploreCard(
                            icon: Icons.alt_route_rounded,
                            title: 'How It Works',
                            subtitle: 'Five simple steps from post to done',
                            route: AppRoutes.howItWorks,
                            isMobile: false,
                          ),
                        ),
                        SizedBox(width: 20),
                        Expanded(
                          child: _ExploreCard(
                            icon: Icons.help_outline_rounded,
                            title: 'FAQ',
                            subtitle: 'Answers to common questions',
                            route: AppRoutes.faq,
                            isMobile: false,
                          ),
                        ),
                        SizedBox(width: 20),
                        Expanded(
                          child: _ExploreCard(
                            icon: Icons.article_outlined,
                            title: 'Blog',
                            subtitle: 'Tips, stories and more',
                            route: AppRoutes.blog,
                            isMobile: false,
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
    );
  }
}

class _ExploreCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final bool isMobile;

  const _ExploreCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.isMobile,
  });

  @override
  State<_ExploreCard> createState() => _ExploreCardState();
}

class _ExploreCardState extends State<_ExploreCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => context.go(widget.route),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
          constraints: BoxConstraints(minHeight: widget.isMobile ? 76 : 100),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF063781), Color(0xFF0758CF)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF063781).withValues(alpha: _isHovered ? 0.35 : 0.22),
                blurRadius: _isHovered ? 34 : 28,
                offset: Offset(0, _isHovered ? 16 : 12),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(
            horizontal: widget.isMobile ? 18 : 26,
            vertical: widget.isMobile ? 16 : 24,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon container (.ic)
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Icon(
                    widget.icon,
                    size: 24,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Title and Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: ReferralFonts.poppins(
                        fontSize: widget.isMobile ? 16 : 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.subtitle,
                      style: ReferralFonts.roboto(
                        fontSize: widget.isMobile ? 13 : 14,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFFD8E8FF),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Arrow Circle (> i)
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: _isHovered ? 0.28 : 0.16),
                ),
                child: const Center(
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: Colors.white,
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
