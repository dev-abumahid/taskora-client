import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';
import 'package:url_launcher/url_launcher.dart';

class WebShellFooter extends StatelessWidget {
  const WebShellFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.pageHPadding,
        vertical: AppDimens.md,
      ),
      height: 80,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Row(
            children: [
              // Copyright
              Text(
                '© 2026 ${AppConstants.companyName}. All rights reserved. ABN ${AppConstants.companyAbn}',
                style: const TextStyle(
                  fontSize: AppDimens.fontSm,
                  color: AppColors.textHint,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  _SocialLogo(
                    assetPath: "assets/icons/social/facebook.svg",
                    openLink: 'https://www.facebook.com/taskoras/',
                  ),
                  const SizedBox(width: AppDimens.sm),
                  _SocialLogo(
                    assetPath: "assets/icons/social/instagram.svg",
                    openLink: 'https://www.instagram.com/taskoras/',
                  ),
                  const SizedBox(width: AppDimens.sm),
                  _SocialLogo(
                    assetPath: "assets/icons/social/tiktok.svg",
                    openLink: 'https://www.tiktok.com/@taskoras',
                  ),
                  const SizedBox(width: AppDimens.sm),
                  _SocialLogo(
                    assetPath: "assets/icons/social/youtube.svg",
                    openLink: 'https://www.youtube.com/@taskoras',
                  ),
                  const SizedBox(width: AppDimens.sm),
                  _SocialLogo(
                    assetPath: "assets/icons/social/blog.svg",
                    tooltip: "Coming Soon",
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialLogo extends StatefulWidget {
  final String assetPath;
  final String? openLink;
  final String? tooltip;
  const _SocialLogo({required this.assetPath, this.openLink, this.tooltip});

  @override
  State<_SocialLogo> createState() => _SocialLogoState();
}

class _SocialLogoState extends State<_SocialLogo> {
  bool _isHovered = false;
  Future<void> _launchUrl() async {
    if (widget.openLink != null) {
      final uri = Uri.parse(widget.openLink!);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const double size = 32;
    const Color backgroundColor = Color(0xFFF2F2F2);
    const double borderRadius = 4;

    Widget child = InkWell(
      onTap: _launchUrl,
      onHover: (hovered) {
        if (mounted && _isHovered != hovered) {
          setState(() => _isHovered = hovered);
        }
      },
      child: AnimatedScale(
        scale: _isHovered ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Center(
            child: ReusableSvgImage(
              assetPath: widget.assetPath,
              width: size * 0.6,
              height: size * 0.6,
            ),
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
