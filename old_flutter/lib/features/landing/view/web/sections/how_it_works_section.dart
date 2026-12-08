import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';

class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.pageHPadding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                alignment: CrossAxisAlignment.start,
                title: 'How ${AppConstants.companyName} ',
                highlightedWord: 'Work',
                subtitle: 'Complete your task in three easy steps',
              ),
              const SizedBox(height: AppDimens.xl2),
              Row(
                children: [
                  Expanded(
                    child: _StepCard(
                      stepNumber: '1',
                      icon: Icons.edit_note_rounded,
                      title: 'Post Your Task',
                      description:
                          'Describe what you need done — from home repairs to cleaning. '
                          'Set your budget and timeline.',
                    ),
                  ),
                  const SizedBox(width: AppDimens.lg),
                  Expanded(
                    child: _StepCard(
                      stepNumber: '2',
                      icon: Icons.format_list_bulleted_rounded,
                      title: 'Get Bids',
                      description:
                          'Receive competitive offers from verified local providers. '
                          'Compare ratings, reviews & pricing.',
                    ),
                  ),
                  const SizedBox(width: AppDimens.lg),
                  Expanded(
                    child: _StepCard(
                      stepNumber: '3',
                      icon: Icons.check_circle_outline_rounded,
                      title: 'Get It Done',
                      description:
                          'Choose your preferred provider, get the job done, '
                          'and pay securely through the platform.',
                    ),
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

class _StepCard extends StatelessWidget {
  final String stepNumber;
  final IconData icon;
  final String title;
  final String description;

  const _StepCard({
    required this.stepNumber,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.xl,
        vertical: AppDimens.xl2,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            ),
            child: Icon(icon, color: AppColors.primary, size: 32),
          ),
          const SizedBox(height: AppDimens.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: AppDimens.fontXl,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
