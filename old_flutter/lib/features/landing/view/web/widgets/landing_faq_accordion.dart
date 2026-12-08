import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class LandingFaqItem {
  final String question;
  final String answer;
  final FaIconData icon;

  const LandingFaqItem({
    required this.question,
    required this.answer,
    required this.icon,
  });
}

/// Shared expandable FAQ cards for landing pages.
class LandingFaqAccordion extends StatefulWidget {
  final List<LandingFaqItem> items;
  final int initialOpenIndex;

  const LandingFaqAccordion({
    super.key,
    required this.items,
    this.initialOpenIndex = 0,
  });

  @override
  State<LandingFaqAccordion> createState() => _LandingFaqAccordionState();
}

class _LandingFaqAccordionState extends State<LandingFaqAccordion> {
  int _openIndex = 0;

  @override
  void initState() {
    super.initState();
    _openIndex = widget.initialOpenIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: widget.items.asMap().entries.map((entry) {
        final item = entry.value;
        final isOpen = entry.key == _openIndex;
        return Container(
          margin: const EdgeInsets.only(bottom: AppDimens.sm),
          decoration: BoxDecoration(
            color: isOpen ? const Color(0xFFF7FBFF) : Colors.white,
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            border: Border.all(color: const Color(0xFFE2ECF8)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D123D80),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            child: Material(
              color: Colors.transparent,
              child: ExpansionTile(
                initiallyExpanded: isOpen,
                onExpansionChanged: (_) {
                  setState(() => _openIndex = isOpen ? -1 : entry.key);
                },
                shape: const RoundedRectangleBorder(side: BorderSide.none),
                collapsedShape: const RoundedRectangleBorder(
                  side: BorderSide.none,
                ),
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.md,
                  vertical: AppDimens.xs,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(
                  64,
                  0,
                  AppDimens.md,
                  AppDimens.md,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(AppDimens.sm),
                  decoration: BoxDecoration(
                    color: AppColors.primaryNew.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  ),
                  child: FaIcon(item.icon, color: AppColors.primaryNew, size: 20),
                ),
                title: Text(
                  item.question,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppDimens.fontMdLg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                trailing: Icon(
                  isOpen ? Icons.remove : Icons.add,
                  color: AppColors.primaryNew,
                ),
                children: [
                  Text(
                    item.answer,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppDimens.fontMd,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
