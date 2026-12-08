import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

class AppPromoBanner extends StatelessWidget {
  const AppPromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 800;

    if (isMobile) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: AppDimens.md),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B4DB0), Color(0xFF0A3C93)],
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            const SizedBox(height: 12),
            const _PromoArtwork(isMobile: true),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 28),
              child: _PromoCopy(isMobile: true),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 250),
            padding: const EdgeInsets.only(
              left: 500,
              right: 48,
              top: 36,
              bottom: 36,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0B4DB0), Color(0xFF0A3C93)],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const _PromoCopy(isMobile: false),
          ),
          const Positioned(
            left: 36,
            bottom: 0,
            child: _PromoArtwork(isMobile: false),
          ),
        ],
      ),
    );
  }
}

class _PromoArtwork extends StatelessWidget {
  final bool isMobile;

  const _PromoArtwork({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return SizedBox(
        height: 200,
        width: 320,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 20,
              bottom: 0,
              child: Image.asset(
                'assets/images/banner-img-1.png',
                height: 185,
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              left: 120,
              bottom: 0,
              child: Image.asset(
                'assets/images/banner-img-2.png',
                height: 200,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 310,
      width: 440,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: Image.asset(
              'assets/images/banner-img-1.png',
              height: 290,
              fit: BoxFit.contain,
            ),
          ),
          Positioned(
            left: 140,
            bottom: 0,
            child: Image.asset(
              'assets/images/banner-img-2.png',
              height: 310,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoCopy extends StatelessWidget {
  final bool isMobile;

  const _PromoCopy({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          isMobile
              ? 'Get More Done with the Taskora App'
              : 'Get More Done with the\nTaskora App',
          textAlign: isMobile ? TextAlign.center : TextAlign.left,
          style: ReferralFonts.poppins(
            fontSize: isMobile ? 26 : 42,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            height: 1.1,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          isMobile
              ? 'Post tasks, manage offers, message providers and track progress — all in one place.'
              : 'Post tasks, manage offers, message providers\nand track progress — all in one place.',
          textAlign: isMobile ? TextAlign.center : TextAlign.left,
          style: ReferralFonts.roboto(
            fontSize: isMobile ? 15 : 18,
            fontWeight: FontWeight.w400,
            color: const Color(0xFFE3EEFF),
            height: 1.45,
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
          children: [
            _PromoStoreButton(
              icon: FontAwesomeIcons.apple,
              smallText: 'Download on the',
              boldText: 'App Store',
              isMobile: isMobile,
            ),
            _PromoStoreButton(
              icon: FontAwesomeIcons.googlePlay,
              smallText: 'GET IT ON',
              boldText: 'Google Play',
              isMobile: isMobile,
            ),
          ],
        ),
      ],
    );
  }
}

class _PromoStoreButton extends StatefulWidget {
  final FaIconData icon;
  final String smallText;
  final String boldText;
  final bool isMobile;

  const _PromoStoreButton({
    required this.icon,
    required this.smallText,
    required this.boldText,
    required this.isMobile,
  });

  @override
  State<_PromoStoreButton> createState() => _PromoStoreButtonState();
}

class _PromoStoreButtonState extends State<_PromoStoreButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: widget.isMobile ? 14 : 20,
          vertical: widget.isMobile ? 8 : 9,
        ),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color:
                _isHovered ? const Color(0xFF888888) : const Color(0xFF444444),
            width: 1,
          ),
          boxShadow: _isHovered
              ? const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            FaIcon(
              widget.icon,
              color: Colors.white,
              size: widget.isMobile ? 22 : 26,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.smallText,
                  style: ReferralFonts.poppins(
                    fontSize: widget.isMobile ? 8.5 : 9.5,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  widget.boldText,
                  style: ReferralFonts.poppins(
                    fontSize: widget.isMobile ? 16 : 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
