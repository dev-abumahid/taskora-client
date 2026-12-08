import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_searchable_dropdown.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/price_range_slider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/searchbar.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';

class ProviderServiceFilters extends ConsumerStatefulWidget {
  final TextEditingController searchController;
  final TextEditingController locationController;
  final void Function(String? value, int? index) onCategoryChanged;
  final ValueChanged<String?> onLocationChanged;

  final void Function(double? min, double? max) onPriceRangeChanged;

  final int selectedCategoryIndex;
  final RangeValues currentPriceValues;
  final RangeValues defaultPriceBounds;
  final VoidCallback onSearch;
  final VoidCallback onClearAll;

  const ProviderServiceFilters({
    super.key,
    required this.searchController,
    required this.locationController,
    required this.onCategoryChanged,
    required this.onLocationChanged,
    required this.onPriceRangeChanged,
    required this.selectedCategoryIndex,
    required this.currentPriceValues,
    required this.onSearch,
    required this.onClearAll,
    this.defaultPriceBounds = const RangeValues(
      AppConstants.minDefaultPrice,
      AppConstants.maxDefaultPrice,
    ),
  });

  @override
  ConsumerState<ProviderServiceFilters> createState() =>
      _ProviderServiceFiltersState();
}

class _ProviderServiceFiltersState
    extends ConsumerState<ProviderServiceFilters> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  late RangeValues _localPriceValues;

  bool get _isDesktopSliderOpen => _overlayEntry != null;

  @override
  void initState() {
    super.initState();
    _localPriceValues = widget.currentPriceValues;
  }

  @override
  void didUpdateWidget(covariant ProviderServiceFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPriceValues != widget.currentPriceValues) {
      _localPriceValues = widget.currentPriceValues;
    }
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _toggleDesktopSlider() {
    if (_isDesktopSliderOpen) {
      _removeOverlay();
      setState(() {});
    } else {
      _localPriceValues = widget.currentPriceValues;
      _showDesktopSliderOverlay();
      setState(() {});
    }
  }

  void _showDesktopSliderOverlay() {
    _removeOverlay();

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setOverlayState) {
            return Stack(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () {
                    _removeOverlay();
                    if (mounted) setState(() {});
                  },
                  child: const SizedBox.expand(),
                ),
                CompositedTransformFollower(
                  link: _layerLink,
                  showWhenUnlinked: false,
                  targetAnchor: Alignment.bottomRight,
                  followerAnchor: Alignment.topRight,
                  offset: const Offset(0, 4),
                  child: Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    child: Container(
                      width: 320,
                      padding: const EdgeInsets.all(AppDimens.md),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          PriceRangeSlider(
                            values: _localPriceValues,
                            min: widget.defaultPriceBounds.start,
                            max: widget.defaultPriceBounds.end,
                            currency: 'AUD',
                            onChanged: (val) {
                              setOverlayState(() {
                                _localPriceValues = val;
                              });
                            },
                          ),
                          const SizedBox(height: AppDimens.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextButton(
                                onPressed: () {
                                  _removeOverlay();
                                  if (mounted) setState(() {});
                                },
                                child: const Text("Close"),
                              ),
                              const SizedBox(width: AppDimens.sm),
                              PrimaryButton(
                                width: 120,
                                onPressed: () {
                                  widget.onPriceRangeChanged(
                                    _localPriceValues.start,
                                    _localPriceValues.end,
                                  );
                                  widget.onSearch();
                                  _removeOverlay();
                                  if (mounted) setState(() {});
                                },
                                label: "Apply",
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _clearAllFilters() {
    _removeOverlay();
    widget.searchController.clear();
    widget.locationController.clear();
    _localPriceValues = widget.defaultPriceBounds;
    widget.onClearAll();

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = LayoutUtils.isMobile(context);

    if (isCompact) {
      return SizedBox(
        height: 40,
        child: Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                child: CustomSearchBar(
                  controller: widget.searchController,
                  borderRadius: BorderRadius.zero,
                  hintColor: const Color(0xFF717272),
                  backgroundColor: Colors.white,
                  onDone: (_) => widget.onSearch(),
                ),
              ),
            ),
            const SizedBox(width: AppDimens.sm),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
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
              ),
              child: IconButton(
                onPressed: _clearAllFilters,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ── Desktop Inline Row ───────────────────────────────────────────────────
    return SizedBox(
      height: 40,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 4,
              child: CustomSearchBar(
                controller: widget.searchController,
                borderRadius: BorderRadius.zero,
                hintColor: const Color(0xFF717272),
                backgroundColor: Colors.white,
                onDone: (_) => widget.onSearch(),
              ),
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: Color(0xFFE8E8E8),
            ),
            Expanded(
              flex: 2,
              child: CustomPaginatedComboBox(
                borderRadius: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.sm,
                  vertical: AppDimens.xs,
                ),
                border: BorderSide.none,
                selectedIndex: widget.selectedCategoryIndex,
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
                  widget.onCategoryChanged(selectedItem.value, index);
                },
              ),
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: Color(0xFFE8E8E8),
            ),
            Expanded(
              flex: 2,
              child: CustomSearchableDropdown<String>(
                controller: widget.locationController,
                borderRadius: 0,
                border: BorderSide.none,
                hintText: "Location",
                onSearch: (query) async => [],
                itemLabel: (item) => item,
                onItemSelected: (v) => widget.onLocationChanged(v),
              ),
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: Color(0xFFE8E8E8),
            ),

            // Price Block with LayerLink Anchor
            Expanded(
              flex: 2,
              child: CompositedTransformTarget(
                link: _layerLink,
                child: Material(
                  color: Colors.white,
                  child: InkWell(
                    onTap: _toggleDesktopSlider,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.sm,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              "Price: \$${widget.currentPriceValues.start.toStringAsFixed(2)}-\$${widget.currentPriceValues.end.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: AppDimens.fontSmMd,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            _isDesktopSliderOpen
                                ? Icons.arrow_drop_up
                                : Icons.arrow_drop_down,
                            color: const Color(0xFF717272),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: Color(0xFFE8E8E8),
            ),
            Container(
              color: Colors.white,
              child: IconButton(
                onPressed: _clearAllFilters,
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Mobile/Tablet Overlay Bottom Dialog ────────────────────────────────────
  void _showFilterDialog(BuildContext context) {
    RangeValues dialogPriceValues = widget.currentPriceValues;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text("More Filters"),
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
                        border: Border.all(color: AppColors.divider),
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      ),
                      child: CustomPaginatedComboBox(
                        borderRadius: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.sm,
                          vertical: AppDimens.xs,
                        ),
                        border: BorderSide.none,
                        selectedIndex: widget.selectedCategoryIndex,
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
                          widget.onCategoryChanged(selectedItem.value, index);
                        },
                      ),
                    ),
                    const SizedBox(height: AppDimens.md),
                    const Text(
                      "Location",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppDimens.sm),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.divider),
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      ),
                      child: CustomSearchableDropdown<String>(
                        controller: widget.locationController,
                        hintText: "Search Location",
                        onSearch: (query) async => [],
                        itemLabel: (item) => item,
                        onItemSelected: (v) => widget.onLocationChanged(v),
                      ),
                    ),
                    const SizedBox(height: AppDimens.lg),

                    PriceRangeSlider(
                      label: "Price Range",
                      values: dialogPriceValues,
                      min: widget.defaultPriceBounds.start,
                      max: widget.defaultPriceBounds.end,
                      currency: 'AUD',
                      onChanged: (val) {
                        setModalState(() {
                          dialogPriceValues = val;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    _clearAllFilters();
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Clear All",
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    widget.onPriceRangeChanged(
                      dialogPriceValues.start,
                      dialogPriceValues.end,
                    );
                    widget.onSearch();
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
