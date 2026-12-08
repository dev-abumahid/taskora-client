import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary — Blue
  // static const Color primary = Color(0xFF3366CC);
  static const Color primary = Color(0xFF025fe0);
  static const Color primaryNew = Color(0xFF025fe0);
  static const Color primaryDark = Color(0xFF2952A3);
  static const Color primaryLight = Color(0xFFE8EEFA);

  // Accent — Orange
  static const Color accent = Color(0xFFEB9229);
  static const Color accentDark = Color(0xFFD07A14);
  static const Color accentLight = Color(0xFFFFF4E8);

  // Neutrals
  static const Color background = Color(0xFFF8F9FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFEAECF0);
  static const Color cardBorder = Color(0xFFE5E7EB);

  // Text
  static const Color subText = Color(0xFF36447b);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textBlack = Color(0xFF2E384D);
  static const Color textGrey100 = Color(0xFFB9B9B9);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3366CC);

  // Landing-specific
  static const Color heroOverlay = Color(0x00000000);
  static const Color heroBackgroundFilter = Color(0xFF1A3A6B);
  static const Color reviewBg = Color(0xFFFFFFFF);

  static const Color starFilled = Color(0xFFF4A623);
  static const Color starEmpty = Color(0xFFD1D5DB);
  static const Color searchButtonBg = Color(0xFFE2E8F0);

  // input foregroundColor
  static const Color inputFieldForegroundColor = Color(0xFF676767);

  static const Color chipBg = Color(0xFFFDF4EA);
  static const Color providerCardBg = Color(0xFFF2FAFA);

  static final cardShadow = BoxShadow(
    color: Colors.grey.withValues(alpha: 0.2),
    offset: Offset(0, 0),
    blurRadius: 9,
    spreadRadius: 0,
  );

  static const status = <String, Color>{
    'posted': Colors.blue,
    'bidding': Color(0xFFEB9229),
    'selected': Colors.cyan,
    'cancellation_awaiting': Color.fromARGB(255, 9, 157, 255),
    'in_progress': Color(0xFF00ACC1),
    'completed': Color(0xFF5AA105),
    'cancelled': Colors.red,
  };

  static final paymentStatus = <String, Color>{
    'pending': Colors.orange,
    'succeeded': Color(0xFF5AA105),
    'failed': Colors.deepOrange,
    'refunded': Colors.grey,
    'disputed': Colors.indigo,
    'canceled': Colors.red,
    'subscriptionOngoing': Colors.lightGreen,
  };
}
