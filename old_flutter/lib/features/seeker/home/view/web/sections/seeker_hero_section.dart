import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/search_bar_widget.dart';

// ─── Constants ────────────────────────────────────────────────────────────────
const _kTrustBarHeight = 100.0;

/// Hero section for logged-in seekers — uses [LoggedInNavBar] in parent page.
class SeekerHeroSection extends StatelessWidget {
  const SeekerHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    return SizedBox(
      height: isMobileOrTablet ? null : 863,
      child: Stack(
        fit: isMobileOrTablet ? StackFit.loose : StackFit.expand,
        children: [
          // ── 1. Gradient + Full-bleed background image ────────────────────
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-1.0, -0.5),
                  end: Alignment(1.0, 0.5),
                  colors: [
                    Color(0xFFEEF6FF),
                    Color(0xFFF7FBFF),
                    Color(0xFFDDEBFB),
                  ],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
              child: Image.asset(
                'assets/images/hero_secctoin_final.png',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),

          // ── 2. Functional UI layer: nav + hero text + trust bar ───────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize:
                isMobileOrTablet ? MainAxisSize.min : MainAxisSize.max,
            children: [
              // Space reserved for the overlaid sticky nav bar
              const SizedBox(height: AppDimens.webNavHeight),

              // Hero text — vertically centred, left-aligned
              isMobileOrTablet
                  ? Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.sizeOf(context).width < 600
                            ? AppDimens.md
                            : AppDimens.lg,
                        vertical: 32,
                      ),
                      child: _buildHeroContent(context, isMobile: true),
                    )
                  : Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.pageHPadding,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppDimens.landingMaxWidth,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 520),
                                child: _buildHeroContent(context,
                                    isMobile: false),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

              // Trust indicators — pinned to bottom
              const _TrustBar(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroContent(BuildContext context, {required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pill badge (.hpill)
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: const Color(0xFF0874F8).withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0874F8).withValues(alpha: 0.08),
                blurRadius: 0,
                spreadRadius: 3,
              ),
              BoxShadow(
                color: const Color(0xFF0874F8).withValues(alpha: 0.10),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF0874F8),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'TASKORA',
                  style: ReferralFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Making Everyday Tasks Easier',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ReferralFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF041256),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Heading (Poppins font 66px desktop / responsive mobile)
        RichText(
          text: TextSpan(
            style: ReferralFonts.poppins(
              fontSize: isMobile
                  ? (MediaQuery.sizeOf(context).width < 380 ? 32 : 40)
                  : 66,
              fontWeight: FontWeight.w700,
              height: 1.15,
              letterSpacing: -0.5,
              color: const Color(0xFF041256),
            ),
            children: const [
              TextSpan(
                text: 'Get Things\nDone with\n',
                style: TextStyle(
                  color: Color(0xFF041256),
                ),
              ),
              TextSpan(
                text: 'Trusted Locals',
                style: TextStyle(
                  color: Color(0xFF025FE0),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppDimens.lg),

        // Subtitle (Roboto font)
        Text(
          isMobile
              ? 'Post any task, get competitive bids from verified providers, and hire with confidence. Australia\'s fastest-growing service marketplace.'
              : 'Post any task, get competitive bids from verified providers,\n'
                  'and hire with confidence. Australia\'s fastest-growing\n'
                  'service marketplace.',
          style: ReferralFonts.roboto(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF55607A),
            height: 1.65,
          ),
        ),

        const SizedBox(height: AppDimens.xl),

        // Search bar → browse providers
        SearchBarWidget(
          targetRoute: RouteNames.browseProviders,
        ),
      ],
    );
  }
}

// ─── Trust Bar ────────────────────────────────────────────────────────────────
class _TrustBar extends StatelessWidget {
  const _TrustBar();

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    const items = [
      _TrustItem(
        icon: Icons.shield_outlined,
        label: 'Verified Providers',
        description: 'Trusted and background-checked',
      ),
      _TrustItem(
        icon: Icons.star_rounded,
        label: 'Rated & Reviewed',
        description: 'Real feedback from customers',
      ),
      _TrustItem(
        icon: Icons.chat_bubble_outline,
        label: 'Secure Messaging',
        description: 'Chat and manage your tasks safely',
      ),
      _TrustItem(
        icon: Icons.credit_card_outlined,
        label: 'Safe Payment',
        description: 'Secure and protected transactions',
      ),
    ];

    return Container(
      height: isMobile ? null : _kTrustBarHeight,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF063781), Color(0xFF0758CF)],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppDimens.md : AppDimens.pageHPadding,
        vertical: isMobile ? AppDimens.md : 0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: isMobile
              ? LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 300 || items.length < 4) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (int i = 0; i < items.length; i++) ...[
                            if (i > 0) const SizedBox(height: AppDimens.sm),
                            items[i],
                          ],
                        ],
                      );
                    }
                    return Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: items[0]),
                            const SizedBox(width: AppDimens.md),
                            Expanded(child: items[1]),
                          ],
                        ),
                        const SizedBox(height: AppDimens.md),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: items[2]),
                            const SizedBox(width: AppDimens.md),
                            Expanded(child: items[3]),
                          ],
                        ),
                      ],
                    );
                  },
                )
              : Row(
                  children: [
                    for (var index = 0; index < items.length; index++) ...[
                      Expanded(child: items[index]),
                      if (index < items.length - 1)
                        const SizedBox(
                          height: 48,
                          child: VerticalDivider(
                            color: Color(0x407AA9E8),
                            thickness: 1,
                            width: 1,
                          ),
                        ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _TrustItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;

  const _TrustItem({
    required this.icon,
    required this.label,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 22, color: const Color(0xFF0874F8)),
        ),
        const SizedBox(width: AppDimens.md),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: ReferralFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: ReferralFonts.roboto(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFBCD9FB),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
