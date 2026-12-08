import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/common/faq/faq_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/app_loader.dart';

/// Reusable FAQ accordion that reads from assets/common/faq.json via [faqProvider].
///
/// [maxItems] optionally limits how many items are shown (e.g. 5 for a preview).
class FaqAccordion extends ConsumerStatefulWidget {
  final int? maxItems;

  const FaqAccordion({super.key, this.maxItems});

  @override
  ConsumerState<FaqAccordion> createState() => _FaqAccordionState();
}

class _FaqAccordionState extends ConsumerState<FaqAccordion> {
  int? _openIndex = 0;

  @override
  Widget build(BuildContext context) {
    final faqAsync = ref.watch(faqProvider);

    return faqAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppDimens.xl2),
        child: Center(child: AppLoader()),
      ),
      error: (e, _) => const SizedBox.shrink(),
      data: (faqs) {
        final items = widget.maxItems != null
            ? faqs.take(widget.maxItems!).toList()
            : faqs;

        return Column(
          children: List.generate(items.length, (i) {
            final isOpen = _openIndex == i;
            final faq = items[i];

            return GestureDetector(
              onTap: () => setState(() => _openIndex = isOpen ? null : i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: AppDimens.sm),
                decoration: BoxDecoration(
                  color: isOpen ? AppColors.primaryLight : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  border: Border.all(
                    color: isOpen ? AppColors.primary : AppColors.divider,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question row
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.lg,
                        vertical: AppDimens.md,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              faq.question,
                              style: TextStyle(
                                fontSize: AppDimens.fontMd,
                                fontWeight: isOpen
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          AnimatedRotation(
                            turns: isOpen ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              Icons.keyboard_arrow_down,
                              color: AppColors.primary,
                              size: AppDimens.iconMd,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Answer (animated expand)
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppDimens.lg,
                          0,
                          AppDimens.lg,
                          AppDimens.md,
                        ),
                        child: Text(
                          faq.answer,
                          style: const TextStyle(
                            fontSize: AppDimens.fontMd,
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ),
                      crossFadeState: isOpen
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 200),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
