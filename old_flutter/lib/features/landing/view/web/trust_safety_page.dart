import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_footer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

const double _maxWidth = AppDimens.landingMaxWidth;
const double _sectionGap = AppDimens.xl4;

// ─── Page ─────────────────────────────────────────────────────────────────────

class TrustSafetyPage extends StatelessWidget {
  const TrustSafetyPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Core Highlight Pillar Cards
    final highlightCards = [
      const _PillarCard(
        icon: Icons.verified_user_outlined,
        title: 'Verified Professionals',
        description:
            'All service providers must complete identity verification and eligibility checks before joining the platform.',
      ),
      const _PillarCard(
        icon: Icons.lock_outline_rounded,
        title: 'Secure Payments',
        description:
            'All transactions are handled through encrypted payment system. Your financial information is always protected.',
      ),
      const _PillarCard(
        icon: Icons.rate_review_outlined,
        title: 'Community Reviews',
        description:
            'Transparent ratings and detailed reviews help you make informed decisions with confidence and peace of mind.',
      ),
      const _PillarCard(
        icon: Icons.support_agent_outlined,
        title: 'Dedicated Support Team',
        description:
            'Our Australian-based safety team monitors activity and responds quickly to reports or suspicious behaviour.',
      ),
    ];
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    final mainSidebar = Sidebar(
      currentLocation: currentLocation,
      items: AppConstants.guestSidebarItems,
      isMobileOrTablet: isMobileOrTablet,
      showUserInfo: false,
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isMobileOrTablet
          ? Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(),
              width: screenWidth,
              child: mainSidebar,
            )
          : null,
      body: Column(
        children: [
          const WebNavBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobileOrTablet
                          ? AppDimens.md
                          : AppDimens.pageHPadding,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: _maxWidth),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: isMobileOrTablet
                                ? AppDimens.lg
                                : AppDimens.xl2,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title
                              SectionHeader(
                                alignment: CrossAxisAlignment.start,
                                title: 'Trust & Safety',
                                showBackButton: !isMobileOrTablet,
                              ),
                              const SizedBox(height: AppDimens.sm),
                              const Text(
                                'Simple steps to get your task done by a trusted local',
                                style: TextStyle(
                                  fontSize: AppDimens.fontMd,
                                  color: AppColors.textSecondary,
                                ),
                              ),

                              const SizedBox(height: AppDimens.xl3),
                              // 1. Identity Verification
                              const _SectionTitle(
                                'How We Keep Our Community Safe',
                              ),
                              const SizedBox(height: AppDimens.sm),
                              const _Body(
                                'We continuously invest in tools, technology, and human review processes to ensure the highest standards of safety. Our commitment includes identity verification, secure payments, transparent reviews, dispute resolution, and proactive fraud detection.'
                                '• Right-to-work confirmation (for providers offering professional services)',
                              ),

                              const SizedBox(height: _sectionGap),

                              // Responsive Highlight Pillar Cards Section
                              isMobileOrTablet
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: highlightCards
                                          .map(
                                            (card) => Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: AppDimens.md,
                                              ),
                                              child: card,
                                            ),
                                          )
                                          .toList(),
                                    )
                                  : Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: highlightCards
                                          .map(
                                            (card) => Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: AppDimens.xs,
                                                    ),
                                                child: card,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),

                              const SizedBox(height: _sectionGap),

                              // 1. Identity Verification
                              const _SectionTitle(
                                'Verified Identities for Real Accountability',
                              ),
                              const SizedBox(height: AppDimens.sm),
                              const _Body(
                                'To protect both customers and service providers, we require valid Australian identification and may request additional verification steps when necessary. Verification helps reduce fraud and ensures that real, qualified people are offering services.\n\n'
                                'Verification Methods We Use:\n'
                                '• Government-issued ID checks\n'
                                '• Biometric or selfie match\n'
                                '• ABN/ACN validation (where applicable)\n'
                                '• Right-to-work confirmation (for providers offering professional services)',
                              ),

                              const SizedBox(height: _sectionGap),

                              // 2. Secure Payments
                              const _SectionTitle(
                                'Safe, Transparent, and Traceable Transactions',
                              ),
                              const SizedBox(height: AppDimens.sm),
                              const _Body(
                                'We never release payment until a job is completed. All payments processed through our platform are encrypted and monitored for unusual activity.\n\n'
                                'We protect you with:\n'
                                '• PCI-compliant payment processors\n'
                                '• Instant activity alerts\n'
                                '• Built‑in fraud protection\n'
                                '• Automatic records for every job',
                              ),

                              const SizedBox(height: _sectionGap),

                              // 3. Marketplace Rules
                              const _SectionTitle('Our Marketplace Rules'),
                              const SizedBox(height: AppDimens.sm),
                              const _Body(
                                'To keep our community safe and respectful, all members must follow our Community Standards:\n\n'
                                'You must:\n'
                                '• Provide accurate information\n'
                                '• Communicate respectfully\n'
                                '• Arrive on time and perform services as agreed\n'
                                '• Maintain professionalism at all times\n'
                                '• Respect property and privacy\n'
                                '• Follow Australian laws and licenses related to your service\n\n'
                                'Strictly prohibited:\n'
                                '• Harassment or discrimination\n'
                                '• Fraud, impersonation, or misleading behaviour\n'
                                '• Unsafe or illegal services\n'
                                '• Off‑platform payments\n'
                                '• Abuse of the review system',
                              ),

                              const SizedBox(height: _sectionGap),

                              // 4. Privacy Protection
                              const _SectionTitle(
                                'Your Privacy Is Always Protected',
                              ),
                              const SizedBox(height: AppDimens.sm),
                              const _Body(
                                'We follow Australia’s Privacy Act 1988 (Cth) and apply strong data protection practices to safeguard your personal information.\n\n'
                                'We never share your data with providers until a booking is confirmed. Your information is encrypted and stored securely according to Australian privacy requirements.',
                              ),

                              const SizedBox(height: AppDimens.xl4),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const WebFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shared helpers ───────────────────────────────────────────────────────────

class _PillarCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _PillarCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: AppColors.primary),
          const SizedBox(height: AppDimens.md),
          Text(
            title,
            style: const TextStyle(
              fontSize: AppDimens.fontLg,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimens.xs),
          Text(
            description,
            style: const TextStyle(
              fontSize: AppDimens.fontSmMd,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: AppDimens.fontXl2,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final String text;
  const _Body(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: AppDimens.fontMd,
        color: AppColors.textSecondary,
        height: 1.7,
      ),
    );
  }
}
