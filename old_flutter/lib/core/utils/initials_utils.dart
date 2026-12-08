import 'package:flutter/material.dart';

/// Returns up to 2 uppercase initials from a first and last name.
///
/// Examples:
///   getInitials(firstName: 'John', lastName: 'Doe')  → 'JD'
///   getInitials(firstName: 'John', lastName: null)   → 'J'
///   getInitials(firstName: null,   lastName: null)   → '?'
String getInitials({String? firstName, String? lastName}) {
  final first = (firstName?.trim() ?? '');
  final last = (lastName?.trim() ?? '');
  final fi = first.isNotEmpty ? first[0].toUpperCase() : '';
  final li = last.isNotEmpty ? last[0].toUpperCase() : '';
  final initials = fi + li;
  return initials.isNotEmpty ? initials : '?';
}

/// Derives a deterministic background colour from initials / name text.
/// Uses the same HSV algorithm as [ProfilePic] for visual consistency.
Color initialsColor(String text) {
  if (text.isEmpty || text == '?') return Colors.grey.shade300;
  final charCode = text.codeUnitAt(0);
  int index = -1;
  if (charCode >= 65 && charCode <= 90) {
    index = charCode - 65;
  } else if (charCode >= 97 && charCode <= 122) {
    index = charCode - 97 + 26;
  }
  if (index == -1) return Colors.grey.shade300;
  final hue = index * (360 / 52);
  return HSVColor.fromAHSV(1.0, hue, 0.5, 0.9).toColor();
}
