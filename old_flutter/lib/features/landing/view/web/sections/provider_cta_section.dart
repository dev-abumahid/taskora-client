import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';

const Color _primaryBlue = Color(0xFF0874F8);

class ProviderCtaSection extends StatelessWidget {
  final PublicReferralProgramsData? programsData;

  const ProviderCtaSection({super.key, this.programsData});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 860;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 48,
        vertical: isMobile ? 44 : 84,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF063781), Color(0xFF0758CF)],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(22, 28, 22, 8),
                        child: _CtaCopy(isMobile: true),
                      ),
                      SizedBox(
                        height: 200,
                        width: double.infinity,
                        child: Image.asset(
                          'assets/images/become_provider_page_bottom_bomile_view_image.png',
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ],
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final bannerWidth = constraints.maxWidth;
                      // In HTML: #p-provider .cta .ci { width: 44%; }
                      final imageWidth = bannerWidth * 0.44;

                      return Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              52,
                              44,
                              imageWidth + 24,
                              44,
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              child: const _CtaCopy(isMobile: false),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            top: 0,
                            width: imageWidth,
                            child: Image.asset(
                              'assets/images/become_provider_page_bottom_bomile_view_image.png',
                              fit: BoxFit.contain,
                              alignment: Alignment.bottomRight,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _CtaCopy extends StatelessWidget {
  final bool isMobile;

  const _CtaCopy({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        RichText(
          textAlign: isMobile ? TextAlign.center : TextAlign.left,
          text: TextSpan(
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 28 : 40,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.15,
              letterSpacing: -0.8,
            ),
            children: const [
              TextSpan(text: 'Ready to Start Earning on '),
              TextSpan(
                text: 'Taskora?',
                style: TextStyle(color: Color(0xFF8CCBFF)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Join as a provider today, set up your profile, and start finding work that fits your skills.',
          textAlign: isMobile ? TextAlign.center : TextAlign.left,
          style: ReferralFonts.roboto(
            fontSize: isMobile ? 15 : 17,
            fontWeight: FontWeight.w400,
            color: const Color(0xFFE8F2FF),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 22),
        _CtaButton(
          label: 'Become a Provider',
          onPressed: () => context.go(
            AppRoutes.signup,
            extra: {'initialRole': 'provider'},
          ),
        ),
      ],
    );
  }
}

class _CtaButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const _CtaButton({required this.label, required this.onPressed});

  @override
  State<_CtaButton> createState() => _CtaButtonState();
}

class _CtaButtonState extends State<_CtaButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
          decoration: BoxDecoration(
            color: _isHovered ? const Color(0xFFF3F8FF) : Colors.white,
            borderRadius: BorderRadius.circular(999),
            boxShadow: _isHovered
                ? const [
                    BoxShadow(
                      color: Color(0x38000000),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.arrow_forward_rounded,
                color: _primaryBlue,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: ReferralFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _primaryBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
