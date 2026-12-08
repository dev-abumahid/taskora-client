import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

const double _maxWidth = AppDimens.landingMaxWidth;
const double _sectionGap = AppDimens.xl4;

class GstInformationContent extends StatelessWidget {
  const GstInformationContent({super.key});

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
                  title: 'GST Information',
                  showBackButton: !isMobileOrTablet,
                ),
                const SizedBox(height: AppDimens.sm),
                Text(
                  'Understanding your GST obligations as a service provider or poster on the ${AppConstants.companyName} platform.',
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: _sectionGap),

                // 1. GST for Service Providers
                _SectionTitle('GST for Service Providers'),
                const SizedBox(height: AppDimens.sm),
                const _Body(
                  'If your annual GST turnover is \$75,000 or more, you are required to register for GST with the Australian Taxation Office (ATO). '
                  'This threshold applies to your total business income, including earnings through ${AppConstants.companyName} and any other sources.\n'
                  'Once registered for GST, you must include GST in the price of your services and lodge regular Business Activity Statements (BAS) with the ATO.\n'
                  'If your turnover is below \$75,000, GST registration is optional. However, you may still choose to register voluntarily.',
                ),

                const SizedBox(height: _sectionGap),

                // 2. When GST Applies to Tasks
                _SectionTitle('When GST Applies to Tasks'),
                const SizedBox(height: AppDimens.sm),
                const _Body(
                  'GST applies to a task when the service provider is registered for GST. In this case, the bid amount must be GST-inclusive.\n'
                  'Taskora service fees charged to providers are also subject to GST. '
                  "A tax invoice for ${AppConstants.companyName}'s service fee is provided automatically for each completed task.",
                ),

                const SizedBox(height: _sectionGap),

                // 3. All bids must be GST-inclusive
                _SectionTitle('All bids must be GST-inclusive'),
                const SizedBox(height: AppDimens.sm),
                const _Body(
                  'If you are registered for GST, your bid price must include GST. '
                  'This ensures transparency for task posters and compliance with Australian Consumer Law. '
                  'Do not add GST on top of your quoted price after a bid is accepted.',
                ),

                const SizedBox(height: _sectionGap),

                // 4. Invoices and Tax Responsibilities
                _SectionTitle('Invoices and Tax Responsibilities'),
                const SizedBox(height: AppDimens.sm),
                Text(
                  '${AppConstants.companyName} generates a tax invoice for every completed task. '
                  'These invoices include your ABN (if provided), the task amount, GST component (where applicable), and ${AppConstants.companyName}\'s service fee.\n'
                  'You can download invoices from your task dashboard. We recommend keeping records of all invoices for your BAS lodgement.',
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textSecondary,
                    height: 1.7,
                  ),
                ),

                const SizedBox(height: AppDimens.xl4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Shared helpers ───────────────────────────────────────────────────────────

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
