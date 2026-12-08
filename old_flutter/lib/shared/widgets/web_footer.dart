import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';
import 'package:url_launcher/url_launcher.dart';

/// WebFooter faithfully styled after `<template id="tpl-footer">`
/// from Taskora Final Preview 7 Pages.html
class WebFooter extends StatelessWidget {
  const WebFooter({super.key});

  static const _platformLinks = [
    'Browse Service',
    'Blog',
    'How It Works',
    'Categories',
    'Referral Program',
  ];

  static const _supportLinks = [
    'Help Centre',
    'FAQ',
    'Trust & Safety',
    'Contact Us',
    'About Us',
  ];

  static const _legalLinks = [
    'Terms of Service',
    'Privacy Policy',
    'GST Information',
    'Insurance Policy',
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 860;

    return Container(
      width: double.infinity,
      color: const Color(0xFF08275C),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 48,
        vertical: isMobile ? 40 : 48,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isMobile)
                _buildMobileContent(context)
              else
                _buildDesktopContent(context),
              const Padding(
                padding: EdgeInsets.only(top: 32, bottom: 20),
                child: Divider(
                  color: Color(0x66EAF1FD),
                  height: 1,
                  thickness: 1,
                ),
              ),
              Center(
                child: Text.rich(
                  TextSpan(
                    style: ReferralFonts.roboto(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                    children: const [
                      TextSpan(
                        text: '© 2026 TASKORA. All rights reserved. ABN ',
                      ),
                      TextSpan(
                        text: AppConstants.companyAbn,
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopContent(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Brand & social column (flex: 3)
        Expanded(
          flex: 3,
          child: _buildBrandColumn(context, isMobile: false),
        ),
        const SizedBox(width: 64),
        // Platform links (flex: 2)
        const Expanded(
          flex: 2,
          child: _FooterColumn(
            title: 'Platform',
            links: _platformLinks,
          ),
        ),
        // Support links (flex: 2)
        const Expanded(
          flex: 2,
          child: _FooterColumn(
            title: 'Support',
            links: _supportLinks,
          ),
        ),
        // Legal links (flex: 2)
        const Expanded(
          flex: 2,
          child: _FooterColumn(
            title: 'Legal',
            links: _legalLinks,
          ),
        ),
      ],
    );
  }

  Widget _buildMobileContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBrandColumn(context, isMobile: true),
        const SizedBox(height: 32),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Expanded(
              child: _FooterColumn(
                title: 'Platform',
                links: _platformLinks,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: _FooterColumn(
                title: 'Support',
                links: _supportLinks,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Expanded(
              child: _FooterColumn(
                title: 'Legal',
                links: _legalLinks,
              ),
            ),
            Expanded(child: SizedBox.shrink()),
          ],
        ),
      ],
    );
  }

  Widget _buildBrandColumn(BuildContext context, {required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Taskora Logo: SVG 4 rounded rects + "taskora" matching HTML template
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => context.go(AppRoutes.home),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 26,
                  height: 30,
                  child: CustomPaint(
                    painter: _TaskoraLogoPainter(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'taskora',
                  style: ReferralFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          isMobile
              ? "Australia's trusted marketplace for getting things done. Post a task, get bids, and hire with confidence."
              : "Australia's trusted marketplace for\ngetting things done. Post a task, get\nbids, and hire with confidence.",
          style: ReferralFonts.roboto(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Colors.white,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 20),
        const Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            _SocialIcon(
              icon: "assets/icons/social/facebook.svg",
              url: 'https://www.facebook.com/taskoras/',
            ),
            _SocialIcon(
              icon: "assets/icons/social/instagram.svg",
              url: 'https://www.instagram.com/taskoras/',
            ),
            _SocialIcon(
              icon: "assets/icons/social/tiktok.svg",
              url: 'https://www.tiktok.com/@taskoras',
            ),
            _SocialIcon(
              icon: "assets/icons/social/youtube.svg",
              url: 'https://www.youtube.com/@taskoras',
            ),
            _SocialIcon(
              icon: "assets/icons/social/blog.svg",
              tooltip: 'Coming soon',
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            _StoreButton(icon: Icons.apple, label: 'App Store'),
            _StoreButton(icon: Icons.android, label: 'Play Store'),
          ],
        ),
      ],
    );
  }
}

/// Custom painter for the Taskora icon mark (4 rounded rectangles)
/// faithfully matching `<template id="tpl-logo">` in HTML:
/// `<svg viewBox="0 0 26 30"><rect x="0" y="6" w="9" h="24" rx="2.5"/><rect x="0" y="0" w="9" h="9" rx="2.5"/><rect x="12" y="9" w="14" h="9" rx="2.5"/><rect x="12" y="21" w="14" h="9" rx="2.5"/></svg>`
class _TaskoraLogoPainter extends CustomPainter {
  final Color color;

  const _TaskoraLogoPainter({this.color = Colors.white});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final sx = size.width / 26.0;
    final sy = size.height / 30.0;

    canvas.save();
    canvas.scale(sx, sy);

    const radius = Radius.circular(2.5);

    // Pill 1: x=0, y=6, w=9, h=24
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 6, 9, 24), radius),
      paint,
    );
    // Pill 2: x=0, y=0, w=9, h=9
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 9, 9), radius),
      paint,
    );
    // Pill 3: x=12, y=9, w=14, h=9
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(12, 9, 14, 9), radius),
      paint,
    );
    // Pill 4: x=12, y=21, w=14, h=9
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(12, 21, 14, 9), radius),
      paint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TaskoraLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _FooterColumn extends StatelessWidget {
  final String title;
  final List<String> links;

  const _FooterColumn({required this.title, required this.links});

  static void _navigateTo(BuildContext context, String link) {
    switch (link) {
      // Platform
      case 'Browse Service':
        context.go(AppRoutes.browseServices);
      case 'Blog':
        context.go(AppRoutes.blog);
      case 'How It Works':
        context.go(AppRoutes.howItWorks);
      case 'Categories':
        context.go(AppRoutes.categories);
      case 'Referral Program':
        context.go(AppRoutes.referralProgram);
      // Support
      case 'Help Centre':
        context.go(AppRoutes.helpCentre);
      case 'FAQ':
        context.go(AppRoutes.faq);
      case 'Trust & Safety':
        context.go(AppRoutes.trustSafety);
      case 'Contact Us':
        context.go(AppRoutes.contactUs);
      case 'About Us':
        context.go(AppRoutes.aboutUs);
      // Legal
      case 'Terms of Service':
        context.go(AppRoutes.termsOfService);
      case 'Privacy Policy':
        context.go(AppRoutes.privacyPolicy);
      case 'GST Information':
        context.go(AppRoutes.gstInformation);
      case 'Insurance Policy':
        context.go(AppRoutes.insurancePolicy);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: ReferralFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        ...links.map(
          (link) => _FooterLink(
            label: link,
            onTap: () => _navigateTo(context, link),
          ),
        ),
      ],
    );
  }
}

class _FooterLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterLink({required this.label, required this.onTap});

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return SelectionContainer.disabled(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              widget.label,
              style: ReferralFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Colors.white,
                decoration:
                    _isHovered ? TextDecoration.underline : TextDecoration.none,
                decorationColor: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialIcon extends StatefulWidget {
  final String icon;
  final String? url;
  final String? tooltip;

  const _SocialIcon({required this.icon, this.url, this.tooltip});

  @override
  State<_SocialIcon> createState() => _SocialIconState();
}

class _SocialIconState extends State<_SocialIcon> {
  bool _isHovered = false;

  Future<void> _launchUrl() async {
    if (widget.url != null) {
      final uri = Uri.parse(widget.url!);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget child = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: _launchUrl,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          transform: Matrix4.diagonal3Values(
            _isHovered ? 1.15 : 1.0,
            _isHovered ? 1.15 : 1.0,
            1.0,
          ),
          transformAlignment: Alignment.center,
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0x33F5F5F5), // rgba(245, 245, 245, 0.2)
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: ReusableSvgImage(
            assetPath: widget.icon,
            color: Colors.white,
            width: 16,
            height: 16,
          ),
        ),
      ),
    );

    if (widget.tooltip != null && widget.tooltip!.isNotEmpty) {
      return Tooltip(
        message: widget.tooltip!,
        waitDuration: const Duration(milliseconds: 300),
        child: child,
      );
    }

    return child;
  }
}

class _StoreButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StoreButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '$label: Coming Soon!',
      waitDuration: const Duration(milliseconds: 300),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: ReferralFonts.roboto(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
