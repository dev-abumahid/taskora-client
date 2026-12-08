import 'package:intl/intl.dart';

extension TimeParsing on String {
  /// Converts a 12-hour time string like "4:45 PM"
  /// into 24-hour format "HH:mm"
  String? to24HourFormat() {
    try {
      final inputFormat = DateFormat("h:mm a");
      final dateTime = inputFormat.parse(this);

      return DateFormat("HH:mm").format(dateTime);
    } catch (_) {
      return null;
    }
  }

  /// Get DateTime directly, or null if invalid
  DateTime? toDateTime() {
    try {
      final formate = DateFormat("h:mm a");

      return formate.parse(this);
    } catch (_) {
      return null;
    }
  }
}
