import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class CustomPaginatedComboBox extends StatefulWidget {
  final String? hintText;
  final String? labelText;
  final double? labelTextSize;
  final Color? labelTextColor;
  final String? iconPath;
  final String? errorText;
  final bool isRequired;
  final String? initialLabel;
  final Function(int index, DropdownMenuItem<String> item)? onChanged;

  /// Callback function that takes the next `page` number and returns new items.
  final Future<List<DropdownMenuItem<String>>> Function(int page)? fetchPage;

  final Color backgroundColor;
  final Color? listitemBackgroundColor;
  final Color? listitemForegroundColor;
  final Color foregroundColor;
  final double borderRadius;
  final BorderSide? border;

  /// Custom border for the dropdown popup menu
  final BoxBorder? dropdownBorder;

  final EdgeInsetsGeometry padding;
  final List<DropdownMenuItem<String>> initialItems;
  final bool enabled;
  final int selectedIndex;
  final String? selectedValue;

  const CustomPaginatedComboBox({
    super.key,
    this.labelText,
    this.labelTextSize,
    this.labelTextColor,
    this.hintText = "Hint text",
    this.errorText,
    this.initialItems = const [],
    this.fetchPage,
    this.iconPath,
    this.isRequired = false,
    this.onChanged,
    this.backgroundColor = AppColors.surface,
    this.foregroundColor = AppColors.textSecondary,
    this.listitemBackgroundColor,
    this.listitemForegroundColor,
    this.borderRadius = 5.0,
    this.border,
    this.dropdownBorder,
    this.initialLabel,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimens.sm,
      vertical: AppDimens.sm,
    ),
    this.enabled = true,
    this.selectedIndex = -1,
    this.selectedValue,
  });

  @override
  State<CustomPaginatedComboBox> createState() =>
      _CustomPaginatedComboBoxState();
}

class _CustomPaginatedComboBoxState extends State<CustomPaginatedComboBox> {
  late List<DropdownMenuItem<String>> _internalItems;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  String? _currentValue;
  String? _currentLabel;
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _internalItems = List.from(widget.initialItems);
    _currentValue = widget.selectedValue;
    _currentLabel = widget.initialLabel;
    _syncValueAndLabel();

    if (_internalItems.isEmpty && widget.fetchPage != null) {
      _fetchInitialData();
    }
  }

  Future<void> _fetchInitialData() async {
    if (_isLoadingMore || widget.fetchPage == null) return;
    setState(() => _isLoadingMore = true);

    try {
      final newItems = await widget.fetchPage!(1);
      if (mounted) {
        setState(() {
          _internalItems.addAll(newItems);
          _currentPage = 1;
          _hasMore = newItems.isNotEmpty;
          _isLoadingMore = false;
        });
        _syncValueAndLabel();
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  @override
  void didUpdateWidget(CustomPaginatedComboBox oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.initialItems != oldWidget.initialItems) {
      _internalItems = List.from(widget.initialItems);
    }

    if (widget.selectedValue != oldWidget.selectedValue) {
      _currentValue = widget.selectedValue;
      _syncValueAndLabel();
    }
  }

  /// Updates label directly from item child if found, or holds raw value if not found in list yet.
  void _syncValueAndLabel() {
    if (_currentValue == null) {
      if (widget.selectedIndex >= 0 &&
          widget.selectedIndex < _internalItems.length) {
        final item = _internalItems[widget.selectedIndex];
        _currentValue = item.value;
        _currentLabel = _extractLabel(item);
      }
      return;
    }

    final matchIndex = _internalItems.indexWhere(
      (item) => item.value == _currentValue,
    );
    if (matchIndex != -1) {
      _currentLabel = _extractLabel(_internalItems[matchIndex]);
    } else {
      // Hold value as label directly if not yet loaded in list
      _currentLabel ??= _currentValue;
    }
  }

  String? _extractLabel(DropdownMenuItem<String> item) {
    if (item.child is Text) {
      return (item.child as Text).data;
    }
    return item.value;
  }

  void _toggleDropdown() {
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) setState(() => _isOpen = false);
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            GestureDetector(
              onTap: _closeDropdown,
              behavior: HitTestBehavior.translucent,
              child: const SizedBox.expand(),
            ),
            Positioned(
              width: size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(0.0, size.height + 4.0),
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  color: widget.backgroundColor,
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 250),
                    decoration: BoxDecoration(
                      color:
                          widget.listitemBackgroundColor ??
                          widget.backgroundColor,
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      border:
                          widget.dropdownBorder ??
                          Border.all(
                            color: widget.foregroundColor.withValues(
                              alpha: 0.2,
                            ),
                          ),
                    ),
                    child: StatefulBuilder(
                      builder: (context, setOverlayState) {
                        return NotificationListener<ScrollNotification>(
                          onNotification: (scrollInfo) {
                            if (scrollInfo.metrics.pixels >=
                                scrollInfo.metrics.maxScrollExtent - 50) {
                              if (_hasMore &&
                                  !_isLoadingMore &&
                                  widget.fetchPage != null) {
                                setOverlayState(() => _isLoadingMore = true);

                                final nextPage = _currentPage + 1;
                                widget.fetchPage!(nextPage)
                                    .then((newItems) {
                                      if (mounted) {
                                        _internalItems.addAll(newItems);
                                        setOverlayState(() {
                                          _currentPage = nextPage;
                                          _hasMore = newItems.isNotEmpty;
                                          _isLoadingMore = false;
                                        });
                                        setState(() {
                                          _syncValueAndLabel();
                                        });
                                      }
                                    })
                                    .catchError((_) {
                                      if (mounted) {
                                        setOverlayState(
                                          () => _isLoadingMore = false,
                                        );
                                      }
                                    });
                              }
                            }
                            return false;
                          },
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount:
                                _internalItems.length +
                                ((_hasMore || _isLoadingMore) ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == _internalItems.length) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.0),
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

                              final item = _internalItems[index];
                              final isSelected = item.value == _currentValue;

                              return InkWell(
                                onTap: () {
                                  final label = _extractLabel(item);
                                  setState(() {
                                    _currentValue = item.value;
                                    _currentLabel = label;
                                  });
                                  if (widget.onChanged != null) {
                                    widget.onChanged!(index, item);
                                  }
                                  _closeDropdown();
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimens.sm,
                                    vertical: AppDimens.sm,
                                  ),
                                  color: isSelected
                                      ? widget.foregroundColor.withValues(
                                          alpha: 0.1,
                                        )
                                      : Colors.transparent,
                                  child: DefaultTextStyle(
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(
                                          color:
                                              widget.listitemForegroundColor ??
                                              widget.foregroundColor,
                                          fontSize: AppDimens.fontSm,
                                        ),
                                    child: item.child,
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
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _isOpen = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: LabelledWidget(
        label: widget.labelText,
        labelFontSize: widget.labelTextSize,
        labelColor: widget.labelTextColor,
        errorText: widget.errorText,
        isRequired: widget.isRequired,
        color: widget.enabled
            ? widget.backgroundColor
            : const Color.fromARGB(130, 225, 225, 225),
        borderRadius: widget.borderRadius,
        border: widget.border,
        padding: widget.padding,
        child: InkWell(
          onTap: widget.enabled ? _toggleDropdown : null,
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
                child: Text(
                  _currentLabel ?? widget.hintText ?? '',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: _currentLabel != null
                        ? (widget.enabled
                              ? widget.foregroundColor
                              : widget.foregroundColor.withValues(alpha: 0.6))
                        : (widget.enabled
                              ? widget.foregroundColor.withValues(alpha: 0.6)
                              : widget.foregroundColor.withValues(alpha: 0.3)),
                    fontSize: AppDimens.fontSm,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AnimatedRotation(
                turns: _isOpen ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.arrow_drop_down,
                  color: widget.enabled
                      ? widget.foregroundColor
                      : widget.foregroundColor.withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
