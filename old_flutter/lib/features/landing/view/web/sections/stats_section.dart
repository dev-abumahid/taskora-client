import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/stat_card.dart';

class StatsSection extends StatelessWidget {
  const StatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.pageHPadding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Row(
            children: [
              const Expanded(
                child: StatCard(
                  icon: Icons.electric_bolt_outlined,
                  value: '25,000+',
                  label: 'Task Posted',
                ),
              ),
              const SizedBox(width: AppDimens.md),
              const Expanded(
                child: StatCard(
                  icon: Icons.shield_outlined,
                  value: '8,500+',
                  label: 'Verified Providers',
                ),
              ),
              const SizedBox(width: AppDimens.md),
              const Expanded(
                child: StatCard(
                  icon: Icons.schedule_outlined,
                  value: '< 30 min',
                  label: 'Avg. Response Time',
                ),
              ),
              const SizedBox(width: AppDimens.md),
              const Expanded(
                child: StatCard(
                  icon: Icons.people_outline,
                  value: '20,000+',
                  label: 'Happy Customers',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
