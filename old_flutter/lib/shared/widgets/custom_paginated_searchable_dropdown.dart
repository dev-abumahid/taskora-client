import 'dart:async';
import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class CustomPaginatedSearchableDropdown<T> extends StatefulWidget {
  final String? labelText;
  final double? labelTextSize;
  final FontWeight? labelWeight;
  final Color? labelTextColor;
  final String hintText;
  final String? defaultLabel;
  final String? iconPath;
  final IconData? postIconPath;
  final VoidCallback? onPostIconTap;
  final String? errorText;
  final bool isRequired;

  final Future<List<T>> Function(String query, int page, int limit) onSearch;
  final String Function(T item) itemLabel;
  final void Function(T item)? onItemSelected;
  final void Function()? onCleared;

  final Color backgroundColor;
  final Color foregroundColor;
  final double borderRadius;
  final BorderSide? border;
  final EdgeInsetsGeometry padding;
  final bool enabled;
  final int limit;
  final double fontSize;

  const CustomPaginatedSearchableDropdown({
    super.key,
    this.labelText,
    this.labelTextSize,
    this.labelWeight,
    this.labelTextColor,
    this.hintText = 'Search...',
    this.defaultLabel = 'Select...',
    this.iconPath,
    this.postIconPath,
    this.onPostIconTap,
    this.errorText,
    this.isRequired = false,
    required this.onSearch,
    required this.itemLabel,
    this.onItemSelected,
    this.onCleared,
    this.backgroundColor = AppColors.surface,
    this.foregroundColor = AppColors.textPrimary,
    this.borderRadius = 5.0,
    this.border,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimens.sm,
      vertical: AppDimens.sm,
    ),
    this.enabled = true,
    this.limit = AppConstants.defaultLimitSize,
    this.fontSize = AppDimens.fontSm,
  });

  @override
  State<CustomPaginatedSearchableDropdown<T>> createState() =>
      _CustomPaginatedSearchableDropdownState<T>();
}

class _CustomPaginatedSearchableDropdownState<T>
    extends State<CustomPaginatedSearchableDropdown<T>> {
  final TextEditingController _controller = TextEditingController();
  final LayerLink _layerLink = LayerLink();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _anchorKey = GlobalKey();
  OverlayEntry? _overlayEntry;

  Timer? _debounce;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  String _lastQuery = '';

  List<T> _items = [];

  bool _isEditing = false;
  String? _lastValidLabel;
  int _searchToken = 0;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll); // Add this listener

    if (widget.defaultLabel == null || widget.defaultLabel!.trim().isEmpty) {
      _isEditing = true;
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 50 &&
        !_isLoadingMore &&
        _hasMore &&
        !_isLoading) {
      _fetchMoreItems();
    }
  }

  @override
  void didUpdateWidget(CustomPaginatedSearchableDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Force rebuild when errorText changes from parent widget
    if (widget.errorText != oldWidget.errorText) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _hideOverlay();
    _controller.dispose();
    super.dispose();
  }

  void _enterEditMode() {
    setState(() {
      _isEditing = true;
      _controller.text = _lastValidLabel ?? '';
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    });

    // Only trigger automatic search if there is actual input text
    if (_controller.text.isNotEmpty) {
      _fetchItems(_controller.text);
    } else {
      _fetchItems(
        '',
      ); // Fetch default page 1 items when opening with empty query
    }
  }

  void _exitEditModeWithoutSelection() {
    if (!_isEditing ||
        widget.defaultLabel == null ||
        widget.defaultLabel!.trim().isEmpty) {
      if (_lastValidLabel == null) {
        _hideOverlay();
      }
      return;
    }

    setState(() {
      _isEditing = false;
      _hideOverlay();
    });

    if (_lastValidLabel == null) {
      widget.onCleared?.call();
    }
  }

  void _confirmSelection(T item) {
    final label = widget.itemLabel(item);
    setState(() {
      _lastValidLabel = label;
      if (widget.defaultLabel != null &&
          widget.defaultLabel!.trim().isNotEmpty) {
        _isEditing = false;
      } else {
        _controller.text = label;
      }
      _hideOverlay();
    });
    widget.onItemSelected?.call(item);
  }

  void _onSubmitted(String value) {
    final matches = _items.where((i) => widget.itemLabel(i) == value);
    if (matches.isNotEmpty) {
      _confirmSelection(matches.first);
    } else {
      _exitEditModeWithoutSelection();
    }
  }

  void _showOverlay() {
    if (_overlayEntry != null) return;
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Future<void> _fetchItems(String query) async {
    _lastQuery = query.trim();
    final int requestToken =
        ++_searchToken; // Invalidates any previous pending requests

    setState(() {
      _items = []; // 1. Reset the items list for the new query
      _currentPage = 1; // 2. Reset back to page 1
      _isLoading = true;
      _isLoadingMore = false;
      _hasMore = true;
      _showOverlay();
    });

    _overlayEntry?.markNeedsBuild();

    try {
      final result = await widget.onSearch(
        _lastQuery,
        _currentPage,
        widget.limit,
      );

      // 3. Guard against stale async responses if user kept typing
      if (!mounted || requestToken != _searchToken) return;

      setState(() {
        _items = result;
        _isLoading = false;
        _hasMore = result.length >= widget.limit;
      });
      _overlayEntry?.markNeedsBuild();
    } catch (e) {
      if (!mounted || requestToken != _searchToken) return;
      setState(() {
        _items = [];
        _isLoading = false;
        _hasMore = false;
      });
      _overlayEntry?.markNeedsBuild();
    }
  }

  Future<void> _fetchMoreItems() async {
    if (_isLoadingMore || !_hasMore) return; // Prevent duplicate requests

    final int requestToken = _searchToken;

    setState(() => _isLoadingMore = true);
    _overlayEntry?.markNeedsBuild();

    try {
      final nextPage = _currentPage + 1;
      final result = await widget.onSearch(_lastQuery, nextPage, widget.limit);
      if (!mounted || requestToken != _searchToken) return;

      setState(() {
        _currentPage = nextPage;
        _items.addAll(result);
        _isLoadingMore = false;
        // If fetched items are less than limit, there is no more data
        _hasMore = result.length >= widget.limit;
      });
      _overlayEntry?.markNeedsBuild();
    } catch (e) {
      if (!mounted || requestToken != _searchToken) return;
      setState(() {
        _isLoadingMore = false;
        _hasMore = false; // Stop trying if error occurs
      });
      _overlayEntry?.markNeedsBuild();
    }
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      _fetchItems(value);
    });
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox =
        _anchorKey.currentContext!.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 8),
          child: TapRegion(
            groupId: _anchorKey,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
              // Wrap with StatefulBuilder to respond to rebuilds dynamically
              child: StatefulBuilder(
                builder: (context, setOverlayState) {
                  return Container(
                    constraints: const BoxConstraints(maxHeight: 250),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: _isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : _items.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('No items found'),
                          )
                        : ListView.separated(
                            controller: _scrollController,
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: _items.length + (_hasMore ? 1 : 0),
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              // Bottom loader item
                              if (index == _items.length) {
                                return const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                );
                              }

                              final item = _items[index];
                              return InkWell(
                                onTap: () => _confirmSelection(item),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(
                                    widget.itemLabel(item),
                                    style: TextStyle(
                                      color: widget.foregroundColor,
                                      fontSize: widget.fontSize,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDisplayText() {
    final bool hasValue =
        (_lastValidLabel != null && _lastValidLabel!.trim().isNotEmpty) ||
        (widget.defaultLabel != null && widget.defaultLabel!.trim().isNotEmpty);

    final String textToDisplay =
        (_lastValidLabel != null && _lastValidLabel!.trim().isNotEmpty)
        ? _lastValidLabel!
        : ((widget.defaultLabel != null &&
                  widget.defaultLabel!.trim().isNotEmpty)
              ? widget.defaultLabel!
              : widget.hintText);

    return InkWell(
      onTap: widget.enabled ? _enterEditMode : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(
          textToDisplay,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            color: widget.enabled
                ? (hasValue
                      ? widget.foregroundColor
                      : widget.foregroundColor.withValues(alpha: 0.6))
                : widget.foregroundColor.withValues(alpha: 0.6),
            fontSize: widget.fontSize,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField() {
    return TextField(
      controller: _controller,
      contextMenuBuilder: (context, editableTextState) =>
          const SizedBox.shrink(),
      autofocus:
          (widget.defaultLabel != null &&
          widget.defaultLabel!.trim().isNotEmpty),
      enabled: widget.enabled,
      textInputAction: TextInputAction.search,
      onTap: () {
        if (widget.enabled && _overlayEntry == null && !_isLoading) {
          _fetchItems(_controller.text);
        }
      },
      onChanged: _onChanged,
      onSubmitted: _onSubmitted,
      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
        color: widget.foregroundColor,
        fontSize: widget.fontSize,
      ),
      decoration: InputDecoration(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.zero,
        hintText: widget.hintText,
        hintStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: widget.enabled
              ? widget.foregroundColor.withValues(alpha: 0.6)
              : widget.foregroundColor.withValues(alpha: 0.6),
          fontSize: widget.fontSize,
        ),
        fillColor: Colors.transparent,
        hoverColor: Colors.transparent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final IconData? effectivePostIcon = !widget.enabled
        ? Icons.lock
        : (widget.postIconPath ??
              (_isEditing ? Icons.arrow_drop_up : Icons.arrow_drop_down));

    return CompositedTransformTarget(
      link: _layerLink,
      child: TapRegion(
        key: _anchorKey,
        groupId: _anchorKey,
        onTapOutside: (_) => _exitEditModeWithoutSelection(),
        child: LabelledWidget(
          label: widget.labelText,
          labelFontSize: widget.labelTextSize,
          labelFontWeight: widget.labelWeight,
          labelColor: widget.labelTextColor,
          errorText: widget.errorText,
          isRequired: widget.isRequired,
          color: widget.enabled
              ? widget.backgroundColor
              : const Color(0xFFE8E8E8),
          borderRadius: widget.borderRadius,
          border: widget.errorText != null
              ? const BorderSide(color: Colors.red, width: 1)
              : (widget.border ??
                    BorderSide(
                      color: _isEditing
                          ? AppColors.primary
                          : AppColors.cardBorder,
                      width: 1,
                    )),
          padding: widget.padding,
          child: Row(
            children: [
              if (widget.iconPath != null) ...[
                ReusableSvgImage(
                  assetPath: widget.iconPath!,
                  width: AppDimens.iconSm,
                  height: AppDimens.iconSm,
                  color: widget.foregroundColor,
                ),
                const SizedBox(width: AppDimens.md),
              ],
              Expanded(
                child: _isEditing ? _buildTextField() : _buildDisplayText(),
              ),
              if (effectivePostIcon != null) ...[
                const SizedBox(width: AppDimens.smMd),
                GestureDetector(
                  onTap: widget.onPostIconTap,
                  child: Icon(
                    effectivePostIcon,
                    size: AppDimens.iconSm,
                    color: widget.foregroundColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
