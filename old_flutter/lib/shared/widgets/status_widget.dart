import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

Widget buildStatus(String status) {
  final (label, color) = switch (status.toLowerCase()) {
    'active' => ('Active', const Color(0xFF03A208)),
    'inactive' => ('Inactive', const Color.fromARGB(255, 0, 112, 240)),
    'deleted' => ('Deleted', const Color(0xFFDF3C28)),
    'subscription_ongoing' => ('Subscription Ongoing', const Color(0xFF03A208)),
    'suspended' => ('Suspended', const Color(0xFFB9B9B9)),
    'selected' => ('Selected', const Color(0xFF03A208)),
    'submitted' => ('Submitted', const Color(0xFF03A208)),
    'approved' => ('Approved', const Color(0xFF0035E4)),
    'pending' => ('Pending', const Color(0xFFD4AA00)),
    'rejected' => ('Rejected', const Color(0xFFDF3C28)),
    'warning_sent' => ('Warning Sent', const Color(0xFFE67E22)),
    'resolved' => ('Resolved', const Color(0xFF27AE60)),
    'dismissed' => ('Dismissed', const Color(0xFF7F8C8D)),
    'processed' => ('Processed', const Color(0xFF0028F0)),
    'in_progress' => ('In Progress', const Color.fromRGBO(207, 215, 1, 1)),
    'completed' => ('Completed', const Color.fromRGBO(90, 161, 5, 1)),
    'bidding' => ('Bidding', const Color.fromRGBO(235, 146, 41, 1)),
    'cancellation_awaiting' => (
      'Cancellation awaiting',
      const Color.fromRGBO(235, 146, 41, 1),
    ),
    'posted' => ('Requested', const Color.fromARGB(255, 24, 117, 157)),
    'requested' => ('Requested', const Color(0xFF00B2FF)),
    'to_do' => ('To Do', const Color(0xFF8D0A73)),
    'succeeded' => ('Succeeded', const Color(0xFF25AA04)),
    'refunded' => ('Refunded', const Color(0xFF8904AA)),
    'failed' => ('Failed', AppColors.error),
    'disputed' => ('Disputed', Colors.redAccent),
    'canceled' => ('Canceled', AppColors.textSecondary),
    _ => (
      status.isNotEmpty
          ? '${status[0].toUpperCase()}${status.substring(1)}'
          : status,
      AppColors.textPrimary,
    ),
  };

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: AppDimens.md, vertical: 2),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(AppDimens.radiusFull),
      border: Border.all(color: color, width: 1),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontWeight: FontWeight.w500),
    ),
  );
}
