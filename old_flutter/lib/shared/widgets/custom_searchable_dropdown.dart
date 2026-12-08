import 'dart:async';

import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class CustomSearchableDropdown<T> extends StatefulWidget {
  final String? labelText;
  final double? labelTextSize;
  final Color? labelTextColor;
  final String? hintText;
  final String? iconPath;
  final String? errorText;
  final bool isRequired;
  final TextEditingController? controller;

  /// Called when user presses enter OR stops typing for 1 second.
  /// Return the list to display.
  final Future<List<T>> Function(String query) onSearch;

  /// How each item should be displayed.
  final String Function(T item) itemLabel;

  /// Called when user selects an item.
  final void Function(T item)? onItemSelected;

  final Color backgroundColor;
  final Color foregroundColor;
  final double borderRadius;
  final BorderSide? border;
  final EdgeInsetsGeometry padding;
  final bool enabled;

  const CustomSearchableDropdown({
    super.key,
    this.labelText,
    this.labelTextSize,
    this.labelTextColor,
    this.hintText = 'Search...',
    this.iconPath,
    this.errorText,
    this.isRequired = false,
    this.controller,
    required this.onSearch,
    required this.itemLabel,
    this.onItemSelected,
    this.backgroundColor = AppColors.surface,
    this.foregroundColor = AppColors.textSecondary,
    this.borderRadius = 5.0,
    this.border,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimens.sm,
      vertical: AppDimens.sm,
    ),
    this.enabled = true,
  });

  @override
  State<CustomSearchableDropdown<T>> createState() =>
      _CustomSearchableDropdownState<T>();
}

class _CustomSearchableDropdownState<T>
    extends State<CustomSearchableDropdown<T>> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  Timer? _debounce;
  bool _isLoading = false;
  List<T> _items = [];
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _focusNode.addListener(() {
      setState(() {
        if (!_focusNode.hasFocus) {
          _hideOverlay();
        } else if (_controller.text.isNotEmpty) {
          _showOverlay();
        }
      });
    });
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
    if (query.trim().isEmpty) {
      setState(() {
        _items = [];
        _hideOverlay();
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _showOverlay();
    });

    try {
      final result = await widget.onSearch(query.trim());

      if (!mounted) return;

      setState(() {
        _items = result;
        _isLoading = false;
      });
      _overlayEntry?.markNeedsBuild();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _items = [];
        _isLoading = false;
      });
      _overlayEntry?.markNeedsBuild();
    }
  }

  void _onChanged(String value) {
    if (_errorText != null && value.isNotEmpty) {
      setState(() => _errorText = null);
    }

    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 1), () {
      _fetchItems(value);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _hideOverlay();
    if (widget.controller == null) _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 8),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
            child: Container(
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
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return InkWell(
                          onTap: () {
                            _controller.text = widget.itemLabel(item);
                            _hideOverlay();
                            widget.onItemSelected?.call(item);
                            _focusNode.unfocus();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(widget.itemLabel(item)),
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

  @override
  Widget build(BuildContext context) {
    final String? currentErrorText = widget.errorText ?? _errorText;

    return CompositedTransformTarget(
      link: _layerLink,
      child: LabelledWidget(
        label: widget.labelText,
        labelFontSize: widget.labelTextSize,
        labelColor: widget.labelTextColor,
        errorText: currentErrorText,
        isRequired: widget.isRequired,
        color: widget.enabled
            ? widget.backgroundColor
            : const Color(0xFFB9B9B9),
        borderRadius: widget.borderRadius,
        border: widget.border,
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
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: widget.enabled,
                textInputAction: TextInputAction.search,
                onChanged: _onChanged,
                onSubmitted: (value) {
                  if (value.isEmpty && widget.isRequired) {
                    setState(() => _errorText = 'This field cannot be empty');
                    return;
                  }
                  _debounce?.cancel();
                  _fetchItems(value);
                },
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: widget.enabled
                      ? widget.foregroundColor
                      : widget.foregroundColor.withValues(alpha: 0.6),
                  fontSize: AppDimens.fontSm,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  hintText: widget.hintText,
                  hintStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: widget.enabled
                        ? widget.foregroundColor.withValues(alpha: 0.6)
                        : widget.foregroundColor.withValues(alpha: 0.3),
                    fontSize: AppDimens.fontSm,
                  ),
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  suffixIcon: _isLoading
                      ? const Padding(
                          padding: EdgeInsets.all(8),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
USAGE:

CustomSearchableDropdown<String>(
  labelText: 'Service',
  controller: serviceController,
  onSearch: (query) async {
    return await apiCall(query);
  },
  itemLabel: (item) => item,
  onItemSelected: (item) {
    print(item);
  },
)
*/
