import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/category_model.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/model/ai_analysis_model.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/viewmodel/ai_analysis_provider.dart';

const Color _aiAccentStart = Color(0xFF4F46E5);
const Color _aiAccentEnd = AppColors.primaryNew;

// ─────────────────────────────────────────────────────────────────────────────
// AiIconButton
// Clear, unmistakable AI trigger pill button with sparkle icon + "Ask AI" text.
// ─────────────────────────────────────────────────────────────────────────────

class AiIconButton extends StatelessWidget {
  final bool isLoading;
  final bool hasResults;
  final VoidCallback onTap;

  const AiIconButton({
    super.key,
    required this.isLoading,
    required this.onTap,
    this.hasResults = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: hasResults
          ? 'Re-analyze description with AI'
          : 'Get AI category suggestions from your description',
      child: MouseRegion(
        cursor: isLoading ? SystemMouseCursors.wait : SystemMouseCursors.click,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isLoading ? null : onTap,
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: AppDimens.inputHeight,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_aiAccentStart, _aiAccentEnd],
                ),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                boxShadow: [
                  BoxShadow(
                    color: _aiAccentStart.withValues(alpha: 0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLoading) ...[
                    const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Text(
                      'AI...',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ] else ...[
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 17,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Ask Taskora AI',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AiBubbleCard
// Floating popup listing all AI-suggested categories.
// ─────────────────────────────────────────────────────────────────────────────

class AiBubbleCard extends StatelessWidget {
  final List<AiCategory> categories;
  final String? selectedId;
  final void Function(AiCategory) onSelect;
  final VoidCallback? onDismiss;

  const AiBubbleCard({
    super.key,
    required this.categories,
    required this.onSelect,
    this.selectedId,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 250),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: AppDimens.smMd,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: const Color(0xFFC7D2FE)),
          boxShadow: [
            BoxShadow(
              color: _aiAccentStart.withValues(alpha: 0.14),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 14,
                  color: _aiAccentStart,
                ),
                const SizedBox(width: 5),
                const Expanded(
                  child: Text(
                    'AI Suggestions',
                    style: TextStyle(
                      fontSize: AppDimens.fontXs,
                      color: _aiAccentStart,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onDismiss != null)
                  InkWell(
                    onTap: onDismiss,
                    borderRadius: BorderRadius.circular(12),
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            // ── Category list ───────────────────────────────────────────────
            ...categories.map((cat) {
              final isSelected = cat.id == selectedId;
              return InkWell(
                onTap: () {
                  onSelect(cat);
                  onDismiss?.call();
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFEEF2FF)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        size: 15,
                        color: isSelected ? _aiAccentStart : AppColors.textHint,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          cat.label,
                          style: TextStyle(
                            fontSize: AppDimens.fontMd,
                            color: isSelected
                                ? _aiAccentStart
                                : AppColors.textPrimary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AiSuggestionPicker
// Combines AiIconButton + AiBubbleCard using OverlayPortal.
// ─────────────────────────────────────────────────────────────────────────────

class AiSuggestionPicker extends StatefulWidget {
  final bool isLoading;
  final bool hasResults;
  final VoidCallback onTap;
  final List<AiCategory> categories;
  final String? selectedId;
  final void Function(AiCategory) onSelect;

  const AiSuggestionPicker({
    super.key,
    required this.isLoading,
    required this.hasResults,
    required this.onTap,
    required this.categories,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  State<AiSuggestionPicker> createState() => _AiSuggestionPickerState();
}

class _AiSuggestionPickerState extends State<AiSuggestionPicker> {
  final _controller = OverlayPortalController();
  final _link = LayerLink();

  @override
  void didUpdateWidget(AiSuggestionPicker old) {
    super.didUpdateWidget(old);
    if (widget.hasResults && !old.hasResults) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_controller.isShowing) _controller.show();
      });
    } else if (!widget.hasResults && old.hasResults) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.isShowing) _controller.hide();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _controller,
        overlayChildBuilder: (context) => Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _controller.hide,
              ),
            ),
            CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              targetAnchor: Alignment.topLeft,
              followerAnchor: Alignment.bottomLeft,
              offset: const Offset(0, -8),
              child: AiBubbleCard(
                categories: widget.categories,
                selectedId: widget.selectedId,
                onSelect: widget.onSelect,
                onDismiss: _controller.hide,
              ),
            ),
          ],
        ),
        child: AiIconButton(
          isLoading: widget.isLoading,
          hasResults: widget.hasResults,
          onTap: widget.onTap,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AiCategoryHelperHint
// Contextual 1-line helper shown below the Category row so users understand AI.
// ─────────────────────────────────────────────────────────────────────────────

class AiCategoryHelperHint extends StatelessWidget {
  final AiAnalysisState aiState;

  const AiCategoryHelperHint({super.key, required this.aiState});

  @override
  Widget build(BuildContext context) {
    final isLoading = aiState.status == AiAnalysisStatus.loading;
    final isFailure = aiState.status == AiAnalysisStatus.failure;
    final hasResults = aiState.hasResults;

    final Color iconColor;
    final Color textColor;
    final IconData icon;
    final String message;

    if (isLoading) {
      icon = Icons.auto_awesome_rounded;
      iconColor = _aiAccentStart;
      textColor = _aiAccentStart;
      message =
          'AI is analyzing your description to match the best category...';
    } else if (hasResults) {
      icon = Icons.auto_awesome_rounded;
      iconColor = _aiAccentStart;
      textColor = AppColors.textSecondary;
      final count = aiState.categories.length;
      message =
          'AI suggested $count categor${count == 1 ? 'y' : 'ies'} — pick one or choose any category from the dropdown.';
    } else if (isFailure) {
      icon = Icons.info_outline_rounded;
      iconColor = AppColors.warning;
      textColor = AppColors.textSecondary;
      message =
          'AI suggestions unavailable right now. Please select a category from the dropdown.';
    } else {
      icon = Icons.auto_awesome_rounded;
      iconColor = _aiAccentStart;
      textColor = AppColors.textSecondary;
      message =
          'Write your description above and tap "Ask AI" for instant category suggestions.';
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1.5),
            child: Icon(icon, size: 13, color: iconColor),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 11.5, color: textColor, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AiCategorySelectorField
// Unified searchable dropdown that displays AI suggestions at the top (when
// available) AND always displays all standard categories from the API below.
// Works seamlessly on both Web and Mobile without duplicate-value collisions.
// ─────────────────────────────────────────────────────────────────────────────

class AiCategorySelectorField extends ConsumerStatefulWidget {
  final List<AiCategory> aiSuggestions;
  final AiCategory? selectedAi;
  final CategoryItemModel? selectedBackend;
  final ValueChanged<AiCategory> onAiSelected;
  final ValueChanged<CategoryItemModel> onBackendSelected;

  const AiCategorySelectorField({
    super.key,
    required this.aiSuggestions,
    required this.selectedAi,
    required this.selectedBackend,
    required this.onAiSelected,
    required this.onBackendSelected,
  });

  @override
  ConsumerState<AiCategorySelectorField> createState() =>
      _AiCategorySelectorFieldState();
}

class _AiCategorySelectorFieldState
    extends ConsumerState<AiCategorySelectorField> {
  final LayerLink _layerLink = LayerLink();
  final TextEditingController _searchCtrl = TextEditingController();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  String _searchQuery = '';

  Timer? _debounce;
  final List<CategoryItemModel> _items = [];
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingInitial = false;
  bool _isLoadingMore = false;
  bool _hasError = false;
  int _fetchToken = 0;

  @override
  void didUpdateWidget(AiCategorySelectorField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_overlayEntry != null &&
        (oldWidget.aiSuggestions != widget.aiSuggestions ||
            oldWidget.selectedAi != widget.selectedAi ||
            oldWidget.selectedBackend != widget.selectedBackend)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _overlayEntry?.markNeedsBuild();
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCategoriesPage({
    required int page,
    required bool reset,
  }) async {
    if (reset) {
      _isLoadingInitial = true;
      _isLoadingMore = false;
      _hasError = false;
      _currentPage = 1;
      _hasMore = true;
      _items.clear();
    } else {
      if (_isLoadingMore || _isLoadingInitial || !_hasMore) return;
      _isLoadingMore = true;
    }

    final token = ++_fetchToken;
    _overlayEntry?.markNeedsBuild();

    try {
      final response = await ref.read(
        searchableCategoryProvider((page, _searchQuery)).future,
      );
      if (!mounted || token != _fetchToken) return;

      final existingIds = _items.map((e) => e.value).toSet();
      final incoming = response.items
          .where((e) => !existingIds.contains(e.value))
          .toList();

      _items.addAll(incoming);
      _currentPage = page;
      _hasMore = response.totalPages > page
          ? true
          : response.items.length >= AppConstants.defaultLimitSize;
      _isLoadingInitial = false;
      _isLoadingMore = false;
      _hasError = false;
    } catch (_) {
      if (!mounted || token != _fetchToken) return;
      _isLoadingInitial = false;
      _isLoadingMore = false;
      _hasError = _items.isEmpty;
    }

    _overlayEntry?.markNeedsBuild();
  }

  void _onSearchChanged(String val) {
    final normalized = val.trim();
    _overlayEntry?.markNeedsBuild();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      if (_searchQuery == normalized && _items.isNotEmpty) return;
      _searchQuery = normalized;
      _loadCategoriesPage(page: 1, reset: true);
    });
  }

  void _toggleDropdown() {
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    _searchCtrl.clear();
    if (_searchQuery.isNotEmpty) {
      _searchQuery = '';
      _items.clear();
    }
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
    if (_items.isEmpty && !_isLoadingInitial) {
      _loadCategoriesPage(page: 1, reset: true);
    }
  }

  void _closeDropdown() {
    _removeOverlay();
    if (mounted) {
      setState(() => _isOpen = false);
    }
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;

    final spaceBelow =
        screenHeight - viewInsetsBottom - (offset.dy + size.height);
    final spaceAbove = offset.dy;
    final openUpward = spaceBelow < 240 && spaceAbove > spaceBelow;
    final maxMenuHeight = math.max(
      180.0,
      math.min(340.0, (openUpward ? spaceAbove : spaceBelow) - 16),
    );

    return OverlayEntry(
      builder: (overlayContext) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: _closeDropdown,
                behavior: HitTestBehavior.translucent,
                child: const SizedBox.expand(),
              ),
            ),
            Positioned(
              width: size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                targetAnchor: openUpward
                    ? Alignment.topLeft
                    : Alignment.bottomLeft,
                followerAnchor: openUpward
                    ? Alignment.bottomLeft
                    : Alignment.topLeft,
                offset: Offset(0, openUpward ? -6 : 6),
                child: Material(
                  color: Colors.transparent,
                  child: StatefulBuilder(
                    builder: (ctx, setOverlayState) {
                      return Container(
                        constraints: BoxConstraints(maxHeight: maxMenuHeight),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusMd,
                          ),
                          border: Border.all(color: AppColors.cardBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Inline quick search
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                              child: SizedBox(
                                height: 36,
                                child: TextField(
                                  controller: _searchCtrl,
                                  onChanged: _onSearchChanged,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Search categories...',
                                    hintStyle: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textHint,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.search_rounded,
                                      size: 16,
                                      color: AppColors.textHint,
                                    ),
                                    suffixIcon: _searchCtrl.text.isNotEmpty
                                        ? IconButton(
                                            padding: EdgeInsets.zero,
                                            icon: const Icon(
                                              Icons.close_rounded,
                                              size: 15,
                                              color: AppColors.textHint,
                                            ),
                                            onPressed: () {
                                              _searchCtrl.clear();
                                              _onSearchChanged('');
                                            },
                                          )
                                        : null,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    filled: true,
                                    fillColor: AppColors.background,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: const BorderSide(
                                        color: AppColors.cardBorder,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: const BorderSide(
                                        color: AppColors.cardBorder,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: const BorderSide(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const Divider(height: 1, color: AppColors.divider),
                            Flexible(child: _buildMenuBody()),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMenuBody() {
    final queryLower = _searchCtrl.text.trim().toLowerCase();
    final filteredAi = widget.aiSuggestions.where((cat) {
      if (queryLower.isEmpty) return true;
      return cat.label.toLowerCase().contains(queryLower);
    }).toList();

    final filteredBackend = _items;

    final isLoadingBackend = _isLoadingInitial && filteredBackend.isEmpty;
    final hasBackendError = _hasError && filteredBackend.isEmpty;

    if (filteredAi.isEmpty &&
        filteredBackend.isEmpty &&
        !isLoadingBackend &&
        !hasBackendError) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        child: Text(
          'No matching categories found.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (scrollInfo.metrics.pixels >=
            scrollInfo.metrics.maxScrollExtent - 60) {
          if (_hasMore && !_isLoadingInitial && !_isLoadingMore) {
            _loadCategoriesPage(page: _currentPage + 1, reset: false);
          }
        }
        return false;
      },
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 4),
        shrinkWrap: true,
        children: [
          // ── Section 1: AI Suggested Categories ──────────────────────────────
          if (filteredAi.isNotEmpty) ...[
            _buildSectionHeader(
              icon: Icons.auto_awesome_rounded,
              title: 'AI Suggested',
              color: _aiAccentStart,
              bgColor: const Color(0xFFF5F7FF),
            ),
            ...filteredAi.map((cat) {
              final isSelected = widget.selectedAi?.id == cat.id;
              return _buildAiRow(cat, isSelected);
            }),
            if (filteredBackend.isNotEmpty ||
                isLoadingBackend ||
                hasBackendError)
              const Divider(height: 1, color: AppColors.divider),
          ],

          // ── Section 2: Paginated Standard Categories ────────────────────────
          if (filteredBackend.isNotEmpty || isLoadingBackend || hasBackendError)
            _buildSectionHeader(
              icon: Icons.grid_view_rounded,
              title: widget.aiSuggestions.isNotEmpty
                  ? 'All Categories'
                  : 'Categories',
              color: AppColors.textSecondary,
              bgColor: AppColors.background,
            ),

          if (isLoadingBackend)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (hasBackendError)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Failed to load categories',
                      style: TextStyle(fontSize: 12.5, color: AppColors.error),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _loadCategoriesPage(page: 1, reset: true),
                    child: const Text(
                      'Retry',
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            ...filteredBackend.map((cat) {
              final isSelected =
                  widget.selectedAi == null &&
                  widget.selectedBackend?.value == cat.value;
              return _buildBackendRow(cat, isSelected);
            }),
            if (_isLoadingMore)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: bgColor,
      child: Row(
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiRow(AiCategory cat, bool isSelected) {
    return InkWell(
      onTap: () {
        widget.onAiSelected(cat);
        _closeDropdown();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        color: isSelected ? const Color(0xFFEEF2FF) : Colors.transparent,
        child: Row(
          children: [
            const Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: _aiAccentStart,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                cat.label,
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: isSelected ? _aiAccentStart : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE0E7FF),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'AI Pick',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: _aiAccentStart,
                ),
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              const Icon(Icons.check_rounded, size: 16, color: _aiAccentStart),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBackendRow(CategoryItemModel cat, bool isSelected) {
    return InkWell(
      onTap: () {
        widget.onBackendSelected(cat);
        _closeDropdown();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.08)
            : Colors.transparent,
        child: Row(
          children: [
            Expanded(
              child: Text(
                cat.level,
                style: TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: isSelected
                      ? AppColors.primaryDark
                      : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.check_rounded,
                size: 16,
                color: AppColors.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAiSelected = widget.selectedAi != null;
    final hasValue = isAiSelected || widget.selectedBackend != null;
    final displayText =
        widget.selectedAi?.label ??
        widget.selectedBackend?.level ??
        'Select category';

    return CompositedTransformTarget(
      link: _layerLink,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: InkWell(
          onTap: _toggleDropdown,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          child: Container(
            height: AppDimens.inputHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.smMd),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(
                color: _isOpen
                    ? (isAiSelected ? _aiAccentStart : AppColors.primary)
                    : (isAiSelected
                          ? const Color(0xFFA5B4FC)
                          : AppColors.cardBorder),
                width: _isOpen ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                if (isAiSelected) ...[
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 17,
                    color: _aiAccentStart,
                  ),
                  const SizedBox(width: 8),
                ] else if (widget.selectedBackend != null) ...[
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 17,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    displayText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      fontWeight: hasValue ? FontWeight.w500 : FontWeight.w400,
                      color: hasValue
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                    ),
                  ),
                ),
                if (isAiSelected) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'AI',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _aiAccentStart,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 4),
                AnimatedRotation(
                  turns: _isOpen ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 180),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
