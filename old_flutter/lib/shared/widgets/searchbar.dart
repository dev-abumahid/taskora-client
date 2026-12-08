import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';

class CustomSearchBar extends StatefulWidget {
  final String hintText;
  final VoidCallback? onTap;
  final Function(String)? onDone;
  final Function(String)? onChanged;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color hintColor;
  final Color iconColor;
  final BorderRadius? borderRadius;
  final TextEditingController controller;
  final double fontSize;
  final List suggestions;
  final Function(dynamic)? onSuggestionSelected;
  final Border border;

  const CustomSearchBar({
    super.key,
    this.hintText = 'Search',
    required this.controller,
    this.onTap,
    this.onChanged,
    this.onDone,
    this.onSuggestionSelected,
    this.fontSize = 14,
    this.foregroundColor = const Color(0xFF717272),
    this.backgroundColor = const Color(0xFFE6F5F5),
    this.hintColor = const Color(0xFF717272),
    this.iconColor = const Color(0xFF717272),
    this.borderRadius,
    this.suggestions = const [],
    this.border = const Border(),
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  @override
  void dispose() {
    _hideSuggestions();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant CustomSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.suggestions != oldWidget.suggestions) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.suggestions.isNotEmpty) {
          _showSuggestions();
          _overlayEntry?.markNeedsBuild();
        } else {
          _hideSuggestions();
        }
      });
    }
  }

  void _showSuggestions() {
    if (_overlayEntry != null) return;

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          width: size.width,
          child: CompositedTransformFollower(
            link: _layerLink,
            offset: Offset(0, size.height + 5),
            showWhenUnlinked: false,
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: widget.suggestions.length,
                  itemBuilder: (context, index) {
                    final item = widget.suggestions[index];
                    return ListTile(
                      title: Text(item['label']),
                      onTap: () {
                        widget.controller.text = item['label'];
                        widget.onSuggestionSelected?.call(index);
                        _hideSuggestions();
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideSuggestions() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
            border: widget.border,
          ),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.search, color: widget.iconColor, size: 15),
              const SizedBox(width: 8),
              Expanded(
                child: CustomInputBox(
                  backgroundColor: Colors.transparent,
                  hintText: widget.hintText,
                  controller: widget.controller,
                  padding: EdgeInsets.zero,
                  foregroundColor: widget.foregroundColor,
                  onDone: widget.onDone,
                  onChanged: widget.onChanged,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
