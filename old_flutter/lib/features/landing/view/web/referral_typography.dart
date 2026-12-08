import 'package:flutter/material.dart';

/// Central typography helper for Referral Program page.
/// Directly binds to local asset fonts 'Poppins' and 'Roboto' from pubspec.yaml.
class ReferralFonts {
  ReferralFonts._();

  /// Poppins font (used for headings, numbers, badges, amounts)
  static TextStyle poppins({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w700,
    Color color = const Color(0xFF041256),
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
    TextDecoration? decoration,
    Color? decorationColor,
  }) {
    return TextStyle(
      fontFamily: 'Poppins',
      fontFamilyFallback: const ['Roboto', 'system-ui', 'sans-serif'],
      
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration,
      decorationColor: decorationColor,
    );
  }

  /// Roboto font (used for body, subtitles, descriptions, buttons, rules)
  static TextStyle roboto({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color color = const Color(0xFF44526E),
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
    TextDecoration? decoration,
    Color? decorationColor,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontFamilyFallback: const ['system-ui', '-apple-system', 'sans-serif'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration,
      decorationColor: decorationColor,
    );
  }
}
