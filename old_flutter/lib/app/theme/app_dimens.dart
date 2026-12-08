/// All spacing, padding, border radius, icon sizes, and font sizes
/// in one place. Use these variables instead of hardcoded numbers.
///
/// Usage:
///   padding: EdgeInsets.all(AppDimens.md)
///   borderRadius: BorderRadius.circular(AppDimens.radiusMd)
///   fontSize: AppDimens.fontLg
library;

class AppDimens {
  AppDimens._();

  // ─── Spacing / Padding ───────────────────────────────────────────────────
  /// 2.0
  static const double xxs = 2.0;

  /// 4.0
  static const double xs = 4.0;

  /// 8.0
  static const double sm = 8.0;

  /// 12.0
  static const double smMd = 12.0;

  /// 16.0
  static const double md = 16.0;

  /// 20.0
  static const double mdLg = 20.0;

  /// 24.0
  static const double lg = 24.0;

  /// 32.0
  static const double xl = 32.0;

  /// 40.0
  static const double xl2 = 40.0;

  /// 48.0
  static const double xl3 = 48.0;

  /// 64.0
  static const double xl4 = 64.0;

  // ─── Border Radius ───────────────────────────────────────────────────────
  /// 4.0
  static const double radiusSm = 4.0;

  /// 8.0
  static const double radiusMd = 8.0;

  /// 12.0
  static const double radiusLg = 12.0;

  /// 16.0
  static const double radiusXl = 16.0;

  /// 24.0
  static const double radiusXxl = 24.0;

  /// 100.0 — fully rounded (pill / circle)
  static const double radiusFull = 100.0;

  // ─── Font Sizes ──────────────────────────────────────────────────────────
  /// 10.0
  static const double fontXs = 10.0;

  /// 12.0
  static const double fontSm = 12.0;

  /// 13.0
  static const double fontSmMd = 13.0;

  /// 14.0
  static const double fontMd = 14.0;

  /// 15.0
  static const double fontMdLg = 15.0;

  /// 16.0
  static const double fontLg = 16.0;

  /// 18.0
  static const double fontXl = 18.0;

  /// 20.0
  static const double fontXl2 = 20.0;

  /// 24.0
  static const double fontXl3 = 24.0;

  /// 28.0
  static const double fontXl4 = 28.0;

  /// 32.0
  static const double fontDisplay = 32.0;

  // ─── Icon Sizes ──────────────────────────────────────────────────────────
  /// 16.0
  static const double iconSm = 16.0;

  /// 20.0
  static const double iconMd = 20.0;

  /// 24.0
  static const double iconLg = 24.0;

  /// 32.0
  static const double iconXl = 32.0;

  /// 48.0
  static const double iconXxl = 48.0;

  // ─── Component Sizes ─────────────────────────────────────────────────────
  /// Button height — 48.0
  static const double buttonHeight = 48.0;

  /// Input field height — 52.0
  static const double inputHeight = 52.0;

  /// Search bar height for landing hero — 60.0
  static const double searchBarHeight = 60.0;

  /// App bar height — 56.0
  static const double appBarHeight = 56.0;

  /// Bottom nav bar height — 64.0
  static const double bottomNavHeight = 64.0;

  /// Card default elevation — 0
  static const double cardElevation = 0.0;

  // ─── Layout — Web Specific ───────────────────────────────────────────────
  /// Web sidebar width — 220.0
  static const double sidebarWidth = 248.0;

  /// Web content max width (forms, centered panels) — 440.0
  static const double contentMaxWidth = 440.0;

  /// Web page horizontal padding — 48.0
  static const double pageHPadding = 48.0;

  /// Landing page section horizontal padding — 80.0
  /// Applied consistently from LandingPage for all sections.
  static const double landingHPadding = 80.0;

  // ─── Layout — Mobile Specific ────────────────────────────────────────────
  /// Mobile screen horizontal padding — 20.0
  static const double screenHPadding = 20.0;

  /// Mobile screen vertical padding — 24.0
  static const double screenVPadding = 24.0;

  // ─── Landing Page ─────────────────────────────────────────────────────────
  /// Max width for landing page content — 1200.0
  static const double landingMaxWidth = 1200.0;

  /// Hero section height — 700.0
  static const double heroHeight = 700.0;

  /// Vertical gap between landing sections — 80.0
  static const double sectionSpacing = 80.0;

  /// Web nav bar height — 64.0
  static const double webNavHeight = 72.0;

  /// Footer vertical padding — 48.0
  static const double footerPadding = 48.0;
}
