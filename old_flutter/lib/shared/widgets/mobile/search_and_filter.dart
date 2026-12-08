import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/category_model.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/skill_item.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/skills_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_text_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/price_range_slider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class Filter {
  final CategoryItemModel? category;
  final SkillItem? skill;
  final String? location;
  final double? minPrice;
  final double? maxPrice;

  Filter({
    this.category,
    this.skill,
    this.location,
    this.minPrice,
    this.maxPrice,
  });
}

class SearchAndFilter extends StatefulWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final Function(Filter value) onApplyFilter;
  final VoidCallback? onClearFilter;
  final String hintText;
  final Duration debounceDuration;
  final bool showSkillFilter;
  final Filter? initialFilter;

  const SearchAndFilter({
    super.key,
    this.controller,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.hintText = "Search products",
    this.debounceDuration = const Duration(seconds: 2),
    this.showSkillFilter = false,
    this.initialFilter,
    required this.onApplyFilter,
    required this.onClearFilter,
  });

  @override
  State<SearchAndFilter> createState() => _SearchAndFilterState();
}

class _SearchAndFilterState extends State<SearchAndFilter> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(widget.debounceDuration, () {
      widget.onSearchChanged?.call(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: _SearchBar(
            controller: widget.controller,
            onChanged: widget.onSearchChanged != null ? _onChanged : null,
            onSubmitted: (value) {
              _debounce?.cancel();
              widget.onSearchSubmitted?.call(value);
            },
            hintText: widget.hintText,
          ),
        ),
        const SizedBox(width: AppDimens.md),
        _FilterButton(
          onTap: () {
            showFilterBottomSheet(
              context: context,
              showSkillFilter: widget.showSkillFilter,
              initialFilter: widget.initialFilter,
              onApplyFilter: widget.onApplyFilter,
              onClearFilter: widget.onClearFilter,
            );
          },
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String hintText;

  const _SearchBar({
    this.controller,
    this.onChanged,
    this.onSubmitted,
    required this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: AppColors.textHint,
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(AppDimens.smMd),
          child: SvgPicture.asset(
            'assets/icons/mobile/search_icon.svg',
            width: 30,
            height: 30,
          ),
        ),
        border: InputBorder.none,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          borderSide: const BorderSide(
            color: Color(0xFFD1E0FF),
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        fillColor: AppColors.primaryLight,
        filled: true,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
      style: const TextStyle(
        fontSize: AppDimens.fontMd,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _FilterButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: Container(
        height: AppDimens.inputHeight,
        width: AppDimens.inputHeight,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        ),
        child: const Icon(Icons.tune, color: Colors.white),
      ),
    );
  }
}

/// Shows the responsive Filter Bottom Sheet.
void showFilterBottomSheet({
  required BuildContext context,
  required Function(Filter value) onApplyFilter,
  required VoidCallback? onClearFilter,
  bool showSkillFilter = false,
  Filter? initialFilter,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => _FilterBottomSheet(
      onApplyFilter: onApplyFilter,
      onClearFilter: onClearFilter,
      showSkillFilter: showSkillFilter,
      initialFilter: initialFilter,
    ),
  );
}

/// Backwards-compatible alias that opens the bottom sheet.
void showFilterDialog({
  required BuildContext context,
  required Function(Filter value) onApplyFilter,
  required VoidCallback? onClearFilter,
  bool showSkillFilter = false,
  Filter? initialFilter,
}) {
  showFilterBottomSheet(
    context: context,
    onApplyFilter: onApplyFilter,
    onClearFilter: onClearFilter,
    showSkillFilter: showSkillFilter,
    initialFilter: initialFilter,
  );
}

class _FilterBottomSheet extends ConsumerStatefulWidget {
  final Function(Filter value) onApplyFilter;
  final VoidCallback? onClearFilter;
  final bool showSkillFilter;
  final Filter? initialFilter;

  const _FilterBottomSheet({
    required this.onApplyFilter,
    this.onClearFilter,
    this.showSkillFilter = false,
    this.initialFilter,
  });

  @override
  ConsumerState<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends ConsumerState<_FilterBottomSheet> {
  CategoryItemModel? _selectedCategory;
  SkillItem? _selectedSkill;
  late final TextEditingController _locationController;
  late RangeValues _priceRange;

  // Accordion states for dropdowns inside the bottom sheet
  bool _categoryOpen = false;
  bool _skillOpen = false;

  // Category immediate-load + search + pagination state
  final TextEditingController _categorySearchCtrl = TextEditingController();
  final ScrollController _categoryScrollCtrl = ScrollController();
  Timer? _categoryDebounce;
  List<CategoryItemModel> _categories = [];
  bool _catLoading = false;
  bool _catLoadingMore = false;
  bool _catHasMore = true;
  int _catPage = 1;
  String _catQuery = '';
  int _catRequestToken = 0;

  // Skill search state
  final TextEditingController _skillSearchCtrl = TextEditingController();
  String _skillQuery = '';

  @override
  void initState() {
    super.initState();
    final init = widget.initialFilter;
    _selectedCategory = init?.category;
    _selectedSkill = init?.skill;
    _locationController = TextEditingController(text: init?.location ?? '');
    _priceRange = RangeValues(
      init?.minPrice ?? AppConstants.minDefaultPrice,
      init?.maxPrice ?? AppConstants.maxDefaultPrice,
    );
    _categoryScrollCtrl.addListener(_onCategoryScroll);
    // Pre-fetch page 1 so opening Category shows items instantaneously
    Future.microtask(() => _fetchCategories(query: '', reset: true));
  }

  @override
  void dispose() {
    _categoryDebounce?.cancel();
    _categorySearchCtrl.dispose();
    _categoryScrollCtrl.dispose();
    _skillSearchCtrl.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _onCategoryScroll() {
    if (_categoryScrollCtrl.position.pixels >=
            _categoryScrollCtrl.position.maxScrollExtent - 48 &&
        !_catLoading &&
        !_catLoadingMore &&
        _catHasMore) {
      _fetchCategories(query: _catQuery, reset: false);
    }
  }

  Future<void> _fetchCategories({
    required String query,
    required bool reset,
  }) async {
    final trimmed = query.trim();
    if (reset) {
      final token = ++_catRequestToken;
      setState(() {
        _catQuery = trimmed;
        _catPage = 1;
        _catLoading = true;
        _catLoadingMore = false;
        _catHasMore = true;
      });
      try {
        final res = await ref.read(
          searchableCategoryProvider((1, trimmed)).future,
        );
        if (!mounted || token != _catRequestToken) return;
        setState(() {
          _categories = res.items;
          _catLoading = false;
          _catHasMore = res.items.length >= AppConstants.defaultLimitSize;
        });
      } catch (_) {
        if (!mounted || token != _catRequestToken) return;
        setState(() {
          _catLoading = false;
          _catHasMore = false;
        });
      }
    } else {
      if (_catLoadingMore || !_catHasMore) return;
      final token = _catRequestToken;
      final nextPage = _catPage + 1;
      setState(() => _catLoadingMore = true);
      try {
        final res = await ref.read(
          searchableCategoryProvider((nextPage, _catQuery)).future,
        );
        if (!mounted || token != _catRequestToken) return;
        setState(() {
          _catPage = nextPage;
          _categories = [..._categories, ...res.items];
          _catLoadingMore = false;
          _catHasMore = res.items.length >= AppConstants.defaultLimitSize;
        });
      } catch (_) {
        if (!mounted || token != _catRequestToken) return;
        setState(() {
          _catLoadingMore = false;
          _catHasMore = false;
        });
      }
    }
  }

  void _toggleCategoryDropdown() {
    final next = !_categoryOpen;
    setState(() {
      _categoryOpen = next;
      if (next) _skillOpen = false;
    });
    if (next && _categories.isEmpty && !_catLoading) {
      _fetchCategories(query: _categorySearchCtrl.text, reset: true);
    }
  }

  void _toggleSkillDropdown() {
    if (_selectedCategory == null || _selectedCategory!.value.trim().isEmpty) {
      return;
    }
    setState(() {
      _skillOpen = !_skillOpen;
      if (_skillOpen) _categoryOpen = false;
    });
  }

  void _resetFields() {
    setState(() {
      _selectedCategory = null;
      _selectedSkill = null;
      _locationController.clear();
      _priceRange = RangeValues(
        AppConstants.minDefaultPrice,
        AppConstants.maxDefaultPrice,
      );
      _categoryOpen = false;
      _skillOpen = false;
      _skillSearchCtrl.clear();
      _skillQuery = '';
    });
  }

  void _applyFilter() {
    widget.onApplyFilter(
      Filter(
        category: _selectedCategory,
        skill: _selectedSkill,
        location: _locationController.text.trim(),
        minPrice: _priceRange.start.round().toDouble(),
        maxPrice: _priceRange.end.round().toDouble(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                ),
              ),
            ),

            // Sheet Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.lg,
                AppDimens.xs,
                AppDimens.sm,
                AppDimens.sm,
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Filter Providers',
                      style: TextStyle(
                        fontSize: AppDimens.fontXl,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _resetFields,
                    child: const Text(
                      'Reset',
                      style: TextStyle(
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                      size: 22,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.cardBorder),

            // Scrollable Filter Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.lg,
                  AppDimens.md,
                  AppDimens.lg,
                  AppDimens.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Category ──────────────────────────────────────────
                    const Text(
                      'Category',
                      style: TextStyle(
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.xs),
                    _buildCategorySelector(),

                    // ── Skill (when enabled) ──────────────────────────────
                    if (widget.showSkillFilter) ...[
                      const SizedBox(height: AppDimens.mdLg),
                      const Text(
                        'Skill',
                        style: TextStyle(
                          fontSize: AppDimens.fontMd,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppDimens.xs),
                      _buildSkillSelector(),
                    ],

                    const SizedBox(height: AppDimens.mdLg),

                    // ── Location ──────────────────────────────────────────
                    const Text(
                      'Location',
                      style: TextStyle(
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.xs),
                    CustomTextField(
                      controller: _locationController,
                      hint: 'Enter suburb, city or state...',
                      prefixIcon: const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.textHint,
                        size: 20,
                      ),
                    ),

                    const SizedBox(height: AppDimens.mdLg),

                    // ── Price Range ───────────────────────────────────────
                    PriceRangeSlider(
                      label: 'Price Range',
                      values: _priceRange,
                      currency: 'AUD',
                      onChanged: (values) =>
                          setState(() => _priceRange = values),
                    ),
                  ],
                ),
              ),
            ),

            // Pinned Bottom Action Bar
            const Divider(height: 1, color: AppColors.cardBorder),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.lg,
                AppDimens.md,
                AppDimens.lg,
                AppDimens.lg,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      isOutlined: true,
                      height: 48,
                      label: 'Clear Filter',
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      onPressed: () {
                        widget.onClearFilter?.call();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  const SizedBox(width: AppDimens.smMd),
                  Expanded(
                    child: PrimaryButton(
                      height: 48,
                      label: 'Apply Filter',
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      onPressed: _applyFilter,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    final hasSelection =
        _selectedCategory != null && _selectedCategory!.level.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: _toggleCategoryDropdown,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.md,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(
                color: _categoryOpen ? AppColors.primary : AppColors.cardBorder,
                width: _categoryOpen ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.category_outlined,
                  size: 18,
                  color: AppColors.textHint,
                ),
                const SizedBox(width: AppDimens.sm),
                Expanded(
                  child: Text(
                    hasSelection ? _selectedCategory!.level : 'All Categories',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      fontWeight: hasSelection
                          ? FontWeight.w500
                          : FontWeight.w400,
                      color: hasSelection
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                    ),
                  ),
                ),
                if (hasSelection)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = null;
                        _selectedSkill = null;
                        _skillOpen = false;
                        _skillSearchCtrl.clear();
                        _skillQuery = '';
                      });
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.close,
                        size: 17,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                Icon(
                  _categoryOpen
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
        if (_categoryOpen) ...[
          const SizedBox(height: AppDimens.xs),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(color: AppColors.cardBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: SizedBox(
                    height: 38,
                    child: TextField(
                      controller: _categorySearchCtrl,
                      onChanged: (val) {
                        _categoryDebounce?.cancel();
                        _categoryDebounce = Timer(
                          const Duration(milliseconds: 400),
                          () => _fetchCategories(query: val, reset: true),
                        );
                      },
                      style: const TextStyle(fontSize: AppDimens.fontSmMd),
                      decoration: InputDecoration(
                        hintText: 'Search categories...',
                        hintStyle: const TextStyle(
                          fontSize: AppDimens.fontSmMd,
                          color: AppColors.textHint,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 18,
                          color: AppColors.textHint,
                        ),
                        suffixIcon: _categorySearchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 16),
                                onPressed: () {
                                  _categorySearchCtrl.clear();
                                  _fetchCategories(query: '', reset: true);
                                },
                              )
                            : null,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppColors.cardBorder,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppColors.cardBorder,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.cardBorder),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 210),
                  child: _catLoading
                      ? const Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        )
                      : _categories.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: Text(
                              'No categories found',
                              style: TextStyle(
                                fontSize: AppDimens.fontSmMd,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          controller: _categoryScrollCtrl,
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount:
                              _categories.length + (_catLoadingMore ? 1 : 0),
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: Color(0xFFF3F4F6),
                          ),
                          itemBuilder: (context, index) {
                            if (index == _categories.length) {
                              return const Padding(
                                padding: EdgeInsets.all(10),
                                child: Center(
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              );
                            }
                            final cat = _categories[index];
                            final isSelected =
                                _selectedCategory?.value == cat.value;
                            return InkWell(
                              onTap: () {
                                setState(() {
                                  if (_selectedCategory?.value != cat.value) {
                                    _selectedSkill = null;
                                    _skillSearchCtrl.clear();
                                    _skillQuery = '';
                                  }
                                  _selectedCategory = cat;
                                  _categoryOpen = false;
                                });
                              },
                              child: Container(
                                color: isSelected
                                    ? AppColors.primaryLight
                                    : Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDimens.md,
                                  vertical: 11,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        cat.level,
                                        style: TextStyle(
                                          fontSize: AppDimens.fontMd,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check,
                                        size: 18,
                                        color: AppColors.primary,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSkillSelector() {
    final category = _selectedCategory;
    if (category == null || category.value.trim().isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, size: 17, color: AppColors.textSecondary),
            SizedBox(width: AppDimens.sm),
            Expanded(
              child: Text(
                'Select a category first to filter by skill',
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textHint,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final skillsAsync = ref.watch(categorySkillsProvider(category.value));

    return skillsAsync.when(
      loading: () => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: AppDimens.sm),
            Text(
              'Loading skills...',
              style: TextStyle(
                fontSize: AppDimens.fontMd,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      error: (_, __) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Failed to load skills',
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: AppColors.error,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => ref.invalidate(categorySkillsProvider(category.value)),
              child: const Text(
                'Retry',
                style: TextStyle(
                  fontSize: AppDimens.fontSmMd,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
      data: (skills) {
        if (skills.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.md,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Text(
              'No skills available for this category',
              style: TextStyle(
                fontSize: AppDimens.fontMd,
                color: AppColors.textHint,
              ),
            ),
          );
        }

        final hasSelection =
            _selectedSkill != null &&
            skills.any((s) => s.value == _selectedSkill!.value);
        final query = _skillQuery.trim().toLowerCase();
        final filtered = query.isEmpty
            ? skills
            : skills
                .where((s) => s.label.toLowerCase().contains(query))
                .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: _toggleSkillDropdown,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.md,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  border: Border.all(
                    color: _skillOpen ? AppColors.primary : AppColors.cardBorder,
                    width: _skillOpen ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.handyman_outlined,
                      size: 18,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: AppDimens.sm),
                    Expanded(
                      child: Text(
                        hasSelection ? _selectedSkill!.label : 'All Skills',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppDimens.fontMd,
                          fontWeight: hasSelection
                              ? FontWeight.w500
                              : FontWeight.w400,
                          color: hasSelection
                              ? AppColors.textPrimary
                              : AppColors.textHint,
                        ),
                      ),
                    ),
                    if (hasSelection)
                      GestureDetector(
                        onTap: () => setState(() => _selectedSkill = null),
                        child: const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: Icon(
                            Icons.close,
                            size: 17,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    Icon(
                      _skillOpen
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            if (_skillOpen) ...[
              const SizedBox(height: AppDimens.xs),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  border: Border.all(color: AppColors.cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (skills.length > 5) ...[
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: SizedBox(
                          height: 38,
                          child: TextField(
                            controller: _skillSearchCtrl,
                            onChanged: (val) =>
                                setState(() => _skillQuery = val),
                            style: const TextStyle(fontSize: AppDimens.fontSmMd),
                            decoration: InputDecoration(
                              hintText: 'Filter skills...',
                              hintStyle: const TextStyle(
                                fontSize: AppDimens.fontSmMd,
                                color: AppColors.textHint,
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                size: 18,
                                color: AppColors.textHint,
                              ),
                              suffixIcon: _skillQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 16),
                                      onPressed: () {
                                        _skillSearchCtrl.clear();
                                        setState(() => _skillQuery = '');
                                      },
                                    )
                                  : null,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.cardBorder,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.cardBorder,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.cardBorder),
                    ],
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: filtered.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(
                                child: Text(
                                  'No matching skills',
                                  style: TextStyle(
                                    fontSize: AppDimens.fontSmMd,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: filtered.length + 1,
                              separatorBuilder: (_, __) => const Divider(
                                height: 1,
                                color: Color(0xFFF3F4F6),
                              ),
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  final isAllSelected = !hasSelection;
                                  return InkWell(
                                    onTap: () => setState(() {
                                      _selectedSkill = null;
                                      _skillOpen = false;
                                    }),
                                    child: Container(
                                      color: isAllSelected
                                          ? AppColors.primaryLight
                                          : Colors.transparent,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppDimens.md,
                                        vertical: 11,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'All Skills',
                                              style: TextStyle(
                                                fontSize: AppDimens.fontMd,
                                                fontWeight: isAllSelected
                                                    ? FontWeight.w600
                                                    : FontWeight.w400,
                                                color: isAllSelected
                                                    ? AppColors.primary
                                                    : AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                          if (isAllSelected)
                                            const Icon(
                                              Icons.check,
                                              size: 18,
                                              color: AppColors.primary,
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                final skill = filtered[index - 1];
                                final isSelected =
                                    _selectedSkill?.value == skill.value;
                                return InkWell(
                                  onTap: () => setState(() {
                                    _selectedSkill = skill;
                                    _skillOpen = false;
                                  }),
                                  child: Container(
                                    color: isSelected
                                        ? AppColors.primaryLight
                                        : Colors.transparent,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppDimens.md,
                                      vertical: 11,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            skill.label,
                                            style: TextStyle(
                                              fontSize: AppDimens.fontMd,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
                                          const Icon(
                                            Icons.check,
                                            size: 18,
                                            color: AppColors.primary,
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
