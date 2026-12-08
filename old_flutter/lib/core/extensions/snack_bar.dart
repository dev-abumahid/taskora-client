import 'package:flutter/material.dart';

extension SnackBarEx on BuildContext {
  /// Shows a success snack bar with a green background.
  void showSuccess(
    String message, {
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onActionPressed,
    String actionLabel = 'OK',
  }) {
    _showSnackBar(
      message,
      backgroundColor: Colors.green,
      icon: Icons.check_circle,
      duration: duration,
      onActionPressed: onActionPressed,
      actionLabel: actionLabel,
    );
  }

  /// Shows an error snack bar with a red background.
  void showError(
    String message, {
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onActionPressed,
    String actionLabel = 'Dismiss',
  }) {
    _showSnackBar(
      message,
      backgroundColor: Colors.red,
      icon: Icons.error,
      duration: duration,
      onActionPressed: onActionPressed,
      actionLabel: actionLabel,
    );
  }

  // Private helper to reduce duplication.
  void _showSnackBar(
    String message, {
    required Color backgroundColor,
    required IconData icon,
    required Duration duration,
    VoidCallback? onActionPressed,
    String actionLabel = 'OK',
  }) {
    // Remove any existing snack bars to avoid overlay conflicts.
    ScaffoldMessenger.of(this).clearSnackBars();

    final snackBar = SnackBar(
      content: Row(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: backgroundColor,
      duration: duration,
      behavior: SnackBarBehavior.floating, // Optional: floating style
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      action: onActionPressed != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: Colors.white,
              onPressed: onActionPressed,
            )
          : null,
    );

    ScaffoldMessenger.of(this).showSnackBar(snackBar);
  }
}
