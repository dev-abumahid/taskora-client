import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class SearchBarWidget extends ConsumerStatefulWidget {
  final VoidCallback? onSearch;
  final String? targetRoute;

  const SearchBarWidget({super.key, this.onSearch, this.targetRoute});

  @override
  ConsumerState<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends ConsumerState<SearchBarWidget> {
  String _selectedCategoryId = '';
  String _selectedCategoryName = 'Select category';
  final _locationController = TextEditingController();

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  void _onSearch(BuildContext context) {
    final location = _locationController.text.trim();
    final route = widget.targetRoute ?? RouteNames.browseServices;
    context.push(
      route,
      extra: <String, String?>{
        'locationText': location.isEmpty ? null : location,
        'categoryId': _selectedCategoryId.isEmpty ? null : _selectedCategoryId,
        'initialCategoryName': _selectedCategoryName == 'Select category'
            ? null
            : _selectedCategoryName,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    // Styling constants changing relative to responsive layout mode
    final containerColor = Colors.white;
    final labelColor = AppColors.textPrimary;
    final inputTextColor = AppColors.textPrimary;
    final searchBtnBg = AppColors.primaryNew;
    final searchBtnText = Colors.white;
    final fieldIconColor = AppColors.primaryNew;

    // Component Content Pieces shared between both Layout variants
    Widget buildCategoryDropdown() {
      return Container(
        constraints: const BoxConstraints(minHeight: AppDimens.searchBarHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: AppDimens.xs,
        ),
        child: Row(
          children: [
            Icon(
              Icons.grid_view_rounded,
              size: AppDimens.iconLg,
              color: fieldIconColor,
            ),
            const SizedBox(width: AppDimens.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: AppDimens.fontSmMd,
                      fontWeight: FontWeight.w600,
                      color: labelColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  CustomPaginatedComboBox(
                    selectedValue: _selectedCategoryId.isEmpty
                        ? null
                        : _selectedCategoryId,
                    initialLabel: _selectedCategoryName == 'Select category'
                        ? null
                        : _selectedCategoryName,
                    border: BorderSide.none,
                    dropdownBorder: Border.all(
                      color: AppColors.cardBorder,
                      width: 1,
                    ),
                    hintText: "Select Category",
                    padding: EdgeInsetsGeometry.zero,
                    backgroundColor: Colors.transparent,
                    foregroundColor: AppColors.textSecondary,
                    listitemForegroundColor: AppColors.textPrimary,
                    listitemBackgroundColor: Colors.white,
                    fetchPage: (page) async {
                      final response = await ref.read(
                        categoryPageProvider(page).future,
                      );
                      return response.items.map((item) {
                        return DropdownMenuItem<String>(
                          value: item.value,
                          child: Text(item.level),
                        );
                      }).toList();
                    },
                    onChanged: (index, selectedItem) {
                      if (selectedItem.value == null) return;

                      setState(() {
                        _selectedCategoryId = selectedItem.value!;
                        _selectedCategoryName =
                            (selectedItem.child as Text).data ??
                            selectedItem.value!;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget buildLocationInput() {
      return Container(
        constraints: const BoxConstraints(minHeight: AppDimens.searchBarHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: AppDimens.xs,
        ),
        child: Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: AppDimens.iconLg,
              color: fieldIconColor,
            ),
            const SizedBox(width: AppDimens.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Location',
                    style: TextStyle(
                      fontSize: AppDimens.fontSmMd,
                      fontWeight: FontWeight.w600,
                      color: labelColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  TextField(
                    controller: _locationController,
                    onSubmitted: (_) => _onSearch(context),
                    decoration: InputDecoration(
                      hintText: null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: true,
                      fillColor: Colors.transparent,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      hint: Text(
                        "Enter Location",
                        style: TextStyle(
                          color: AppColors.textSecondary.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      color: inputTextColor,
                    ),
                    cursorColor: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget buildSearchButton({double? width}) {
      return SizedBox(
        height: 48.0,
        width: width,
        child: PrimaryButton(
          label: 'Search',
          onPressed: widget.onSearch ?? () => _onSearch(context),
          prefixIconWidget: const Icon(
            Icons.search_rounded,
            size: 20,
            color: Colors.white,
          ),
          color: searchBtnBg,
          textColor: searchBtnText,
          fontWeight: FontWeight.w600,
          width: width,
          height: 48.0,
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.xl),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppDimens.xs),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: isMobileOrTablet
            ? Border.all(color: AppColors.divider, width: 1)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: isMobileOrTablet
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                buildCategoryDropdown(),
                const Divider(
                  color: AppColors.divider,
                  height: 1,
                  thickness: 1,
                ),
                buildLocationInput(),
                const SizedBox(height: AppDimens.sm),
                Padding(
                  padding: const EdgeInsets.all(AppDimens.xs),
                  child: buildSearchButton(width: double.infinity),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(flex: 3, child: buildCategoryDropdown()),
                const SizedBox(
                  height: AppDimens.searchBarHeight - AppDimens.md,
                  child: VerticalDivider(
                    color: AppColors.divider,
                    thickness: 1,
                    width: 1,
                  ),
                ),
                Expanded(flex: 3, child: buildLocationInput()),
                Padding(
                  padding: const EdgeInsets.only(right: AppDimens.xs),
                  child: buildSearchButton(width: null),
                ),
              ],
            ),
    );
  }
}
