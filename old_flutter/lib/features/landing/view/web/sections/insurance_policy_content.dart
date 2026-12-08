import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

const double _maxWidth = AppDimens.landingMaxWidth;
const double _sectionGap = AppDimens.xl2;

class InsurancePolicyContent extends StatelessWidget {
  const InsurancePolicyContent({super.key});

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
                  title: 'Taskora Third-Party Insurance Policy',
                  highlightedWord: '',
                  showBackButton: !isMobileOrTablet,
                ),
                const SizedBox(height: AppDimens.xs),
                const Text(
                  'Effective Date: 01/08/2026',
                  style: TextStyle(
                    fontSize: AppDimens.fontSm,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: _sectionGap),

                // 1. PURPOSE
                _SectionTitle('1. Purpose'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora is an online marketplace that connects Service Seekers with independent Service Providers.\n\n'
                  'Taskora may maintain a Third-Party Liability Insurance Policy to provide eligible coverage for approved claims arising from services booked and paid for through the Taskora platform.\n\n'
                  'This insurance is intended to provide an additional level of protection for eligible users. It is not a substitute for a Service Provider maintaining their own insurance where required by law or industry standards.\n\n'
                  'Coverage is always subject to the insurer\'s terms, conditions, exclusions, deductibles, and policy limits.',
                ),

                const SizedBox(height: _sectionGap),

                // 2. WHO IS COVERED?
                _SectionTitle('2. Who Is Covered?'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Subject to eligibility requirements, the policy may cover:\n'
                  '• Registered Service Providers\n'
                  '• Eligible Service Seekers (for covered incidents)\n'
                  '• Taskora (where applicable under the policy)\n\n'
                  'Coverage applies only to eligible bookings made through Taskora.',
                ),

                const SizedBox(height: _sectionGap),

                // 3. WHAT IS COVERED?
                _SectionTitle('3. What Is Covered?'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'The policy may cover legal liability arising from:\n\n'
                  'Personal Injury\n'
                  'Accidental bodily injury to another person occurring during an eligible Taskora booking.\n'
                  'Examples:\n'
                  '• Customer trips over equipment left by the provider.\n'
                  '• Painter accidentally injures another person while working.\n\n'
                  'Property Damage\n'
                  'Accidental damage to third-party property.\n'
                  'Examples:\n'
                  '• Broken window\n'
                  '• Damaged flooring\n'
                  '• Broken furniture\n'
                  '• Damaged appliances\n\n'
                  'Legal Defence Costs\n'
                  'Reasonable legal defence costs approved by the insurer.\n\n'
                  'Compensation\n'
                  'Court-awarded compensation or approved settlements arising from covered incidents.',
                ),

                const SizedBox(height: _sectionGap),

                // 4. RECOMMENDED COVERAGE LIMIT
                _SectionTitle('4. Recommended Coverage Limit'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'A typical starting point for Australian marketplaces is:\n'
                  '• Public Liability: AUD \$20 million per occurrence.\n'
                  '• Professional Indemnity (where applicable): AUD \$5–10 million.\n'
                  '• Cyber Liability Insurance: AUD \$5 million or more, depending on the platform\'s size and risk profile.\n\n'
                  'The appropriate limits depend on Taskora\'s services, transaction volume, and insurer advice.',
                ),

                const SizedBox(height: _sectionGap),

                // 5. ELIGIBILITY REQUIREMENTS
                _SectionTitle('5. Eligibility Requirements'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Coverage generally applies only if:\n'
                  '• The booking was made through Taskora.\n'
                  '• Payment was processed through Taskora.\n'
                  '• Both parties have verified Taskora accounts.\n'
                  '• The service was legal and permitted under Taskora\'s Terms.\n'
                  '• The incident occurred during the booked service period.\n'
                  '• The provider complied with applicable laws and safety requirements.',
                ),

                const SizedBox(height: _sectionGap),

                // 6. EXCLUSIONS
                _SectionTitle('6. Exclusions'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'The policy would typically not cover:\n'
                  '• Intentional or criminal acts.\n'
                  '• Fraud or dishonest conduct.\n'
                  '• Poor workmanship or failure to complete a job.\n'
                  '• Normal wear and tear.\n'
                  '• Contractual disputes.\n'
                  '• Defamation.\n'
                  '• Intellectual property disputes.\n'
                  '• Professional negligence (unless covered by a Professional Indemnity policy).\n'
                  '• Vehicle accidents (covered by motor vehicle insurance).\n'
                  '• Injuries to the Service Provider themselves (workers\' compensation or personal accident insurance may apply instead).\n'
                  '• Cash, jewellery, securities, or other high-value items.\n'
                  '• Illegal activities.\n'
                  '• Acts of war or terrorism.\n'
                  '• Pollution (unless specifically included).\n'
                  '• Known defects existing before the service.',
                ),

                const SizedBox(height: _sectionGap),

                // 7. SERVICE PROVIDER INSURANCE REQUIREMENTS
                _SectionTitle('7. Service Provider Insurance Requirements'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Certain categories of providers may be required to maintain their own insurance before accepting jobs, including but not limited to:\n'
                  '• Electricians\n'
                  '• Plumbers\n'
                  '• Builders\n'
                  '• Carpenters\n'
                  '• Roofers\n'
                  '• Removalists\n'
                  '• Arborists\n'
                  '• Cleaners (commercial)\n'
                  '• Pest controllers\n'
                  '• Security service providers\n\n'
                  'Taskora may request proof of current insurance at any time.',
                ),

                const SizedBox(height: _sectionGap),

                // 8. CLAIMS PROCESS
                _SectionTitle('8. Claims Process'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'To make a claim, the affected party should:\n'
                  '1. Notify Taskora as soon as reasonably possible after the incident.\n'
                  '2. Submit a claim through the Taskora platform.\n'
                  '3. Provide:\n'
                  '   • Booking ID\n'
                  '   • Date and time of the incident\n'
                  '   • Description of the event\n'
                  '   • Photographs (if applicable)\n'
                  '   • Witness details (if available)\n'
                  '   • Police report (where relevant)\n'
                  '   • Quotes or invoices for repairs or losses\n'
                  '4. Cooperate with Taskora and the insurer during the investigation.',
                ),

                const SizedBox(height: _sectionGap),

                // 9. INVESTIGATION
                _SectionTitle('9. Investigation'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora and/or its insurer may:\n'
                  '• Request additional information.\n'
                  '• Inspect damaged property.\n'
                  '• Interview the parties involved.\n'
                  '• Obtain expert reports.\n'
                  '• Accept or deny the claim based on the policy terms.',
                ),

                const SizedBox(height: _sectionGap),

                // 10. NO GUARANTEE OF COVERAGE
                _SectionTitle('10. No Guarantee of Coverage'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Submitting a claim does not guarantee payment.\n\n'
                  'All claims are assessed solely by the insurer in accordance with the insurance policy.',
                ),

                const SizedBox(height: _sectionGap),

                // 11. INDEPENDENT CONTRACTORS
                _SectionTitle('11. Independent Contractors'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Service Providers are independent contractors and are not employees, agents, or representatives of Taskora.\n\n'
                  'Except where required by law or expressly covered by insurance, Service Providers are responsible for maintaining any licences, registrations, permits, and insurance required for the services they provide.',
                ),

                const SizedBox(height: _sectionGap),

                // 12. POLICY CHANGES
                _SectionTitle('12. Policy Changes'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora may amend, replace, suspend, or discontinue this insurance program at any time. Any changes will not affect claims arising from incidents that occurred while the relevant policy was in force, subject to the insurer\'s terms.',
                ),

                const SizedBox(height: AppDimens.xl2),
                const Center(
                  child: Text(
                    'END OF INSURANCE POLICY',
                    style: TextStyle(
                      fontSize: AppDimens.fontSm,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.2,
                    ),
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
        fontSize: AppDimens.fontLg,
        fontWeight: FontWeight.bold,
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
        height: 1.5,
      ),
    );
  }
}
