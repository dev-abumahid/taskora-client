extension TitleCaseExtension on String? {
  String get toTitleCaseFromSnake {
    if (this == null || this!.isEmpty) return '';

    return this!
        .split('_')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }
}
