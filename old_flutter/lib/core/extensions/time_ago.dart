extension TimeAgo on String? {
  String get timeAgo {
    if (this == null || this!.isEmpty) return '';

    try {
      final dateTime = DateTime.parse(this!);
      final now = DateTime.now();
      final diff = now.difference(dateTime);

      // Future dates
      if (diff.isNegative) return 'in the future';

      final seconds = diff.inSeconds;

      if (seconds < 5) return 'just now';
      if (seconds < 60) return '$seconds seconds ago';

      final minutes = seconds ~/ 60;
      if (minutes < 60) return '$minutes ${_pluralize(minutes, 'minute')} ago';

      final hours = minutes ~/ 60;
      if (hours < 24) return '$hours ${_pluralize(hours, 'hour')} ago';

      final days = hours ~/ 24;
      if (days < 30) return '$days ${_pluralize(days, 'day')} ago';

      final months = days ~/ 30;
      if (months < 12) return '$months ${_pluralize(months, 'month')} ago';

      final years = months ~/ 12;
      return '$years ${_pluralize(years, 'year')} ago';
    } catch (_) {
      return 'Invalid date';
    }
  }

  // Helper for singular/plural
  String _pluralize(int count, String word) {
    return count == 1 ? word : '${word}s';
  }
}
