import 'package:flutter/material.dart';

extension TimeOfDayExtension on TimeOfDay {
  /// Returns the time in 12‑hour format, e.g. "3:45 PM"
  String format12Hour() {
    final hour = hourOfPeriod;
    final minute = this.minute.toString().padLeft(2, '0');

    final period = this.period == DayPeriod.am ? 'AM' : 'PM';

    return '$hour:$minute $period';
  }
}
