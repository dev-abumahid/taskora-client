class DatetimeFormatters {
  const DatetimeFormatters._();

  static String getTimeAgo(String? createdAt) {
    if (createdAt == null || createdAt.trim().isEmpty) {
      return 'N/A';
    }

    final createdDate = DateTime.tryParse(createdAt);

    if (createdDate == null) {
      return 'N/A';
    }

    final now = DateTime.now();
    final difference = now.difference(createdDate);

    if (difference.inDays == 0) {
      return 'Today';
    }

    if (difference.inDays == 1) {
      return 'Yesterday';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    }

    if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    }

    final years = (difference.inDays / 365).floor();
    return '$years year${years > 1 ? 's' : ''} ago';
  }

  static String calculateDuration(String? startDate, String? endDate) {
    if (startDate == null ||
        endDate == null ||
        startDate.trim().isEmpty ||
        endDate.trim().isEmpty) {
      return 'N/A';
    }

    final start = DateTime.tryParse(startDate);
    final end = DateTime.tryParse(endDate);

    if (start == null || end == null) {
      return 'N/A';
    }

    int years = end.year - start.year;
    int months = end.month - start.month;
    int days = end.day - start.day;

    if (days < 0) {
      final previousMonth = DateTime(end.year, end.month, 0);
      days += previousMonth.day;
      months--;
    }

    if (months < 0) {
      months += 12;
      years--;
    }

    final parts = <String>[];

    if (years > 0) parts.add('$years year${years > 1 ? 's' : ''}');
    if (months > 0) parts.add('$months month${months > 1 ? 's' : ''}');
    if (days > 0) parts.add('$days day${days > 1 ? 's' : ''}');

    return parts.isEmpty ? '1 day' : parts.join(' ');
  }
}
