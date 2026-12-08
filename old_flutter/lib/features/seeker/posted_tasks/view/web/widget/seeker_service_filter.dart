import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/searchbar.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class SeekerServiceFilters extends ConsumerStatefulWidget {
  final String status;
  final Function({String? search, String? categoryId, String? locationText})
  onSearch;

  const SeekerServiceFilters({
    super.key,
    required this.status,
    required this.onSearch,
  });

  @override
  ConsumerState<SeekerServiceFilters> createState() => _ServiceFiltersState();
}

class _ServiceFiltersState extends ConsumerState<SeekerServiceFilters> {
  late final TextEditingController _searchController;
  late final TextEditingController _locationController;
  String? _selectedCategory;
  int _selectedCategoryIndex = -1;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _locationController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _triggerSearch() {
    widget.onSearch(
      search: _searchController.text.isEmpty ? null : _searchController.text,
      categoryId: _selectedCategory,
      locationText: _locationController.text.isEmpty
          ? null
          : _locationController.text,
    );
  }

  void _clearFilters() {
    _searchController.clear();
    _locationController.clear();
    setState(() {
      _selectedCategory = null;
      _selectedCategoryIndex = -1;
    });
    widget.onSearch(search: null, categoryId: null, locationText: null);
  }

  void _updateCategorySelection(int index, String? categoryValue) {
    setState(() {
      _selectedCategoryIndex = index;
      _selectedCategory = categoryValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = LayoutUtils.isMobileOrTablet(context);

    if (isCompact) {
      return SizedBox(
        height: 40,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  border: Border.all(color: const Color(0xFFE8E8E8)),
                ),
                child: CustomSearchBar(
                  controller: _searchController,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  hintColor: const Color(0xFF717272),
                  backgroundColor: Colors.white,
                  onDone: (_) => _triggerSearch(),
                ),
              ),
            ),
            const SizedBox(width: AppDimens.sm),
            // Mobile Action Panel Trigger
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                border: Border.all(color: const Color(0xFFE8E8E8)),
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.filter_list_rounded,
                  color: AppColors.primary,
                ),
                onPressed: () => _showFilterDialog(context),
              ),
            ),
            const SizedBox(width: AppDimens.sm),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                border: Border.all(color: const Color(0xFFE8E8E8)),
              ),
              child: IconButton(
                onPressed: _clearFilters,
                icon: const Icon(Icons.close, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      );
    }

    // ── Desktop Inline Layout Mode ──────────────────────────────────────────
    return Container(
      constraints: const BoxConstraints(minHeight: 40, maxHeight: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 4,
              child: CustomSearchBar(
                controller: _searchController,
                borderRadius: BorderRadius.circular(0),
                hintColor: const Color(0xFF717272),
                backgroundColor: Colors.white,
                onDone: (_) => _triggerSearch(),
              ),
            ),
            const VerticalDivider(width: 1, color: Color(0xFFE8E8E8)),
            Expanded(
              flex: 2,
              child: CustomPaginatedComboBox(
                borderRadius: 0,
                padding: const EdgeInsets.symmetric(horizontal: AppDimens.sm),
                border: BorderSide.none,
                dropdownBorder: Border.all(
                  color: const Color(0xFFE8E8E8),
                  width: 1.0,
                ),
                selectedIndex: _selectedCategoryIndex,
                selectedValue: _selectedCategory,
                hintText: "Category",
                foregroundColor: const Color(0xFF717272),
                fetchPage: (page) async {
                  final response = await ref.read(
                    categoryPageProvider(page).future,
                  );
                  return response.items.map((cat) {
                    return DropdownMenuItem<String>(
                      value: cat.value,
                      child: Text(cat.level),
                    );
                  }).toList();
                },
                onChanged: (index, selectedItem) {
                  _updateCategorySelection(index, selectedItem.value);
                },
              ),
            ),
            const VerticalDivider(width: 1, color: Color(0xFFE8E8E8)),
            Expanded(
              flex: 2,
              child: CustomInputBox(
                controller: _locationController,
                borderRadius: 0,
                border: BorderSide.none,
                hintText: "Location",
              ),
            ),
            IconButton(onPressed: _clearFilters, icon: const Icon(Icons.close)),
            SizedBox(
              width: 120,
              child: PrimaryButton(
                label: "Search",
                onPressed: _triggerSearch,
                prefixIcon: Icons.search_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Overlay Modal Context for Mobile Viewports ────────────────────────────
  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text("Refine Search"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      "Category",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppDimens.sm),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE8E8E8)),
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      ),
                      child: CustomPaginatedComboBox(
                        borderRadius: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.sm,
                        ),
                        border: BorderSide.none,
                        dropdownBorder: Border.all(
                          color: const Color(0xFFE8E8E8),
                          width: 1.0,
                        ),
                        selectedIndex: _selectedCategoryIndex,
                        selectedValue: _selectedCategory,
                        hintText: "Category",
                        foregroundColor: const Color(0xFF717272),
                        fetchPage: (page) async {
                          final response = await ref.read(
                            categoryPageProvider(page).future,
                          );
                          return response.items.map((cat) {
                            return DropdownMenuItem<String>(
                              value: cat.value,
                              child: Text(cat.level),
                            );
                          }).toList();
                        },
                        onChanged: (index, selectedItem) {
                          _updateCategorySelection(index, selectedItem.value);
                        },
                      ),
                    ),
                    const SizedBox(height: AppDimens.md),
                    const Text(
                      "Location",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppDimens.sm),
                    CustomInputBox(
                      controller: _locationController,
                      hintText: "Enter Location",
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    _clearFilters();
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Clear All",
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    _triggerSearch();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: const Text(
                    "Apply",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
