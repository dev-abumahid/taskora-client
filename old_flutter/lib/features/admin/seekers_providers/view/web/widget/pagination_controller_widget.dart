import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class PaginationControls extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageSelected;

  const PaginationControls({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppDimens.sm,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 16),
            onPressed: currentPage > 1
                ? () => onPageSelected(currentPage - 1)
                : null,
          ),
        ),
        ..._buildPageNumbers(),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_forward_ios, size: 16),
            onPressed: currentPage < totalPages
                ? () => onPageSelected(currentPage + 1)
                : null,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildPageNumbers() {
    final List<Widget> pages = [];

    void addPage(int i) {
      pages.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ChoiceChip(
            showCheckmark: false,
            label: Text('$i'),
            selected: currentPage == i,
            backgroundColor: AppColors.surface,
            onSelected: (selected) {
              if (selected) {
                onPageSelected(i);
              }
            },
            selectedColor: AppColors.primary,
            labelStyle: TextStyle(
              color: currentPage == i ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      );
    }

    if (totalPages <= 7) {
      for (int i = 1; i <= totalPages; i++) addPage(i);
    } else {
      addPage(1);
      if (currentPage > 4) pages.add(const _Ellipsis());

      int start = (currentPage <= 4)
          ? 2
          : (currentPage >= totalPages - 3 ? totalPages - 4 : currentPage - 1);
      int end = (currentPage <= 4)
          ? 5
          : (currentPage >= totalPages - 3 ? totalPages - 1 : currentPage + 1);

      for (int i = start; i <= end; i++) addPage(i);

      if (currentPage < totalPages - 3) pages.add(const _Ellipsis());
      addPage(totalPages);
    }
    return pages;
  }
}

class _Ellipsis extends StatelessWidget {
  const _Ellipsis();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Text('...'),
    );
  }
}
