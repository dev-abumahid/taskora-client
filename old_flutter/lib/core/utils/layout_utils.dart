import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class LayoutUtils {
  /// Returns `true` if the screen width is within mobile bounds.
  static bool isMobile(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width <= AppConstants.phoneBreakpoint;
  }

  /// Returns `true` if the screen width is within tablet bounds.
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width > AppConstants.phoneBreakpoint &&
        width <= AppConstants.tabletBreakpoint;
  }

  /// Returns `true` if the screen width is mobile or tablet sized.
  static bool isMobileOrTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width <= AppConstants.tabletBreakpoint;
  }

  /// Returns `true` if the screen width is desktop sized.
  static bool isDesktop(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width > AppConstants.tabletBreakpoint;
  }
}
