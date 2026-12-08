import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ProfilePic extends StatelessWidget {
  final String imageUrl;
  final String placeholder;
  final double borderRadius;
  final double width;
  final double height;
  final bool imageCircular;

  /// Optional override for the initials displayed in the placeholder avatar.
  /// When provided (e.g. "JD"), this text is shown instead of the first
  /// character of [placeholder].  Pass pre-computed initials from
  /// `getInitials()` in `core/utils/initials_utils.dart`.
  final String? initials;

  const ProfilePic({
    super.key,
    required this.imageUrl,
    required this.placeholder,
    this.initials,
    this.borderRadius = 3.2,
    this.width = 80,
    this.height = 80,
    this.imageCircular = false,
  });

  bool get _isNetworkImage {
    return imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
  }

  Color? _generateColor(String name) {
    if (name.isEmpty) return Colors.grey[300];
    final int charCode = name.codeUnitAt(0);
    int index = -1;

    if (charCode >= 65 && charCode <= 90) {
      index = charCode - 65;
    } else if (charCode >= 97 && charCode <= 122) {
      index = charCode - 97 + 26;
    }

    if (index == -1) return Colors.grey[300];

    final double hue = index * (360 / 52);
    return HSVColor.fromAHSV(1.0, hue, 0.5, 0.9).toColor();
  }

  Widget _buildPlaceholder() {
    // Use explicit initials if provided, otherwise fall back to first char of placeholder.
    final displayText = initials?.isNotEmpty == true
        ? initials!.toUpperCase()
        : (placeholder.isNotEmpty
              ? placeholder.substring(0, 1).toUpperCase()
              : '?');
    // Derive colour from the first character for visual consistency.
    final colorSource = initials?.isNotEmpty == true ? initials! : placeholder;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _generateColor(colorSource),
        borderRadius: BorderRadius.circular(
          imageCircular ? width : borderRadius,
        ),
      ),
      child: Center(
        child: Text(
          displayText,
          style: TextStyle(
            fontSize: height * (displayText.length > 1 ? 0.38 : 0.5),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget child;

    if (imageUrl.isEmpty) {
      child = _buildPlaceholder();
    } else if (_isNetworkImage) {
      child = CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        width: width,
        height: height,
        placeholder: (_, _) => _buildPlaceholder(),
        errorWidget: (_, _, _) => _buildPlaceholder(),
      );
    } else {
      child = Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => _buildPlaceholder(),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(imageCircular ? width : borderRadius),
      child: child,
    );
  }
}
