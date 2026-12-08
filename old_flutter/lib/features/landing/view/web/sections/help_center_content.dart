import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/support_button.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

const double _maxWidth = AppDimens.landingMaxWidth;
const double _sectionGap = AppDimens.xl4;

class HelpCenterContent extends StatelessWidget {
  const HelpCenterContent({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobileOrTablet ? AppDimens.md : AppDimens.pageHPadding,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: isMobileOrTablet ? AppDimens.lg : AppDimens.xl2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                SectionHeader(
                  alignment: CrossAxisAlignment.start,
                  title: 'Help Center',
                  showBackButton: !isMobileOrTablet,
                ),
                const SizedBox(height: AppDimens.sm),
                const Text(
                  'Find answers fast, manage your bookings, and get support when you need it.',
                  style: TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: _sectionGap),

                _HelpIntroCard(isMobile: isMobileOrTablet),

                const SizedBox(height: AppDimens.lg),

                // Get Support button
                PrimaryButton(
                  label: 'Get Support',
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return Dialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                          elevation: 8,
                          clipBehavior: Clip.antiAlias,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 400),
                            child: SupportCard(
                              onClose: () {
                                context.pop();
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                  width: isMobileOrTablet ? double.infinity : null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.xl2,
                    vertical: AppDimens.md,
                  ),
                ),

                const SizedBox(height: _sectionGap),
                _HelpTopicGrid(isMobile: isMobileOrTablet),
                const SizedBox(height: AppDimens.xl2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpIntroCard extends StatelessWidget {
  final bool isMobile;

  const _HelpIntroCard({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? AppDimens.md : AppDimens.xl),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3FF),
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: const Color(0xFFD4E7FF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HelpIcon(icon: Icons.support_agent_outlined),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Support that keeps you moving',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: isMobile ? 20 : 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppDimens.xs),
                Text(
                  '${AppConstants.companyName} connects people who need services with trusted professionals. '
                  'We are here to help keep every task safe, smooth, and easy to manage.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppDimens.fontMd,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpTopicGrid extends StatelessWidget {
  final bool isMobile;

  const _HelpTopicGrid({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    const topics = [
      (
        Icons.lock_outline,
        'Secure by design',
        'Safe payment handling and private account information.',
      ),
      (
        Icons.rate_review_outlined,
        'Clear communication',
        'Transparent reviews and organised conversations.',
      ),
      (
        Icons.flag_outlined,
        'Quick resolution',
        'Simple ways to report concerns and request help.',
      ),
    ];
    return Wrap(
      spacing: AppDimens.md,
      runSpacing: AppDimens.md,
      children: topics
          .map(
            (topic) => SizedBox(
              width: isMobile ? double.infinity : 250,
              child: _HelpTopicCard(
                icon: topic.$1,
                title: topic.$2,
                description: topic.$3,
              ),
            ),
          )
          .toList(),
    );
  }
}

class _HelpTopicCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _HelpTopicCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: const Color(0xFFDCEBFC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D123D80),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HelpIcon(icon: icon),
          const SizedBox(height: AppDimens.sm),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppDimens.fontLg,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppDimens.xs),
          Text(
            description,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppDimens.fontSmMd,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpIcon extends StatelessWidget {
  final IconData icon;

  const _HelpIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.sm),
      decoration: BoxDecoration(
        color: AppColors.primaryNew.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Icon(icon, color: AppColors.primaryNew, size: 24),
    );
  }
}
