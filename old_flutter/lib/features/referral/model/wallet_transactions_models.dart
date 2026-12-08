import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';

class WalletTransactionsResponse {
  final bool success;
  final int statusCode;
  final String message;
  final WalletTransactionsData? data;
  final String? timestamp;

  const WalletTransactionsResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
    this.timestamp,
  });

  factory WalletTransactionsResponse.fromJson(Map<String, dynamic> json) {
    return WalletTransactionsResponse(
      success: json['success'] as bool? ?? false,
      statusCode: json['statusCode'] as int? ?? 200,
      message: json['message'] as String? ?? '',
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? WalletTransactionsData.fromJson(
              json['data'] as Map<String, dynamic>,
            )
          : null,
      timestamp: json['timestamp'] as String?,
    );
  }
}

class WalletTransactionsData {
  final List<WalletTransactionItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const WalletTransactionsData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory WalletTransactionsData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final itemsList = (rawItems is List)
        ? rawItems
            .whereType<Map<String, dynamic>>()
            .map(WalletTransactionItem.fromJson)
            .toList()
        : <WalletTransactionItem>[];

    return WalletTransactionsData(
      items: itemsList,
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}

class WalletTransactionItem {
  final String id;
  final String createdAt;
  final String? updatedAt;
  final String userId;
  final String walletType;
  final String transactionType;
  final String direction;
  final String? balanceBucket;
  final double amount;
  final String currency;
  final double? previousBalance;
  final double? newBalance;
  final String? rewardId;
  final String? referralId;
  final String? jobId;
  final String? paymentId;
  final String? redemptionId;
  final String? withdrawalId;
  final String status;
  final String? description;
  final String? idempotencyKey;
  final String? createdBy;

  const WalletTransactionItem({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    required this.userId,
    required this.walletType,
    required this.transactionType,
    required this.direction,
    this.balanceBucket,
    required this.amount,
    required this.currency,
    this.previousBalance,
    this.newBalance,
    this.rewardId,
    this.referralId,
    this.jobId,
    this.paymentId,
    this.redemptionId,
    this.withdrawalId,
    required this.status,
    this.description,
    this.idempotencyKey,
    this.createdBy,
  });

  factory WalletTransactionItem.fromJson(Map<String, dynamic> json) {
    return WalletTransactionItem(
      id: json['id']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString(),
      userId: json['userId']?.toString() ?? '',
      walletType: json['walletType']?.toString() ?? '',
      transactionType: json['transactionType']?.toString() ?? '',
      direction: json['direction']?.toString() ?? 'credit',
      balanceBucket: json['balanceBucket']?.toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency']?.toString() ?? 'AUD',
      previousBalance: (json['previousBalance'] as num?)?.toDouble(),
      newBalance: (json['newBalance'] as num?)?.toDouble(),
      rewardId: json['rewardId']?.toString(),
      referralId: json['referralId']?.toString(),
      jobId: json['jobId']?.toString(),
      paymentId: json['paymentId']?.toString(),
      redemptionId: json['redemptionId']?.toString(),
      withdrawalId: json['withdrawalId']?.toString(),
      status: json['status']?.toString() ?? 'completed',
      description: json['description']?.toString(),
      idempotencyKey: json['idempotencyKey']?.toString(),
      createdBy: json['createdBy']?.toString(),
    );
  }

  bool get isCredit => direction.toLowerCase() == 'credit';

  bool get isReserved {
    final st = status.toLowerCase();
    final txType = transactionType.toLowerCase();
    return st == 'reserved' || txType == 'cashback_reservation';
  }

  String? get cleanDescription {
    if (description == null || description!.trim().isEmpty) return null;
    var desc = description!.trim();

    // 1. If description is just a raw hex ID or UUID
    final isRawHexId = RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(desc);
    final isRawUuid = RegExp(r'^[0-9a-fA-F-]{32,36}$').hasMatch(desc);
    if (isRawHexId || isRawUuid) return null;

    // 2. Remove known IDs if present in model
    if (referralId != null && referralId!.isNotEmpty) {
      desc = desc.replaceAll(referralId!, '').trim();
    }
    if (rewardId != null && rewardId!.isNotEmpty) {
      desc = desc.replaceAll(rewardId!, '').trim();
    }
    if (jobId != null && jobId!.isNotEmpty) {
      desc = desc.replaceAll(jobId!, '').trim();
    }

    // 3. Remove patterns like "referral id: ...", "referral_id: ...", "ref id: ...", "referral: ..."
    desc = desc.replaceAll(
      RegExp(r'(?:referral|ref)[\s_-]*id[\s:=-]*[a-fA-F0-9]+', caseSensitive: false),
      '',
    );
    desc = desc.replaceAll(
      RegExp(r'referral[\s:=-]+[a-fA-F0-9]{6,}', caseSensitive: false),
      '',
    );

    // 4. Remove any remaining isolated 24-character hex ObjectIds or 32+ char UUIDs
    desc = desc.replaceAll(RegExp(r'\b[a-fA-F0-9]{24}\b'), '');
    desc = desc.replaceAll(
      RegExp(r'\b[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}\b'),
      '',
    );

    // 5. Clean up dangling referral labels
    desc = desc.replaceAll(
      RegExp(r'\(?\s*(?:referral|ref)[\s_-]*id[\s:=-]*\)?', caseSensitive: false),
      '',
    );
    desc = desc.replaceAll(
      RegExp(r'\(?\s*referral[\s:=-]*\)?', caseSensitive: false),
      '',
    );

    // 6. Clean up commas, parens, dashes, colons, underscores, extra spaces
    desc = desc
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\(\s*\)'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^[,\-:\s]+|[,\-:\s]+$'), '')
        .trim();

    return desc.isEmpty ? null : desc;
  }

  String get formattedAmount {
    if (isReserved) {
      return '\$${amount.toStringAsFixed(2)}';
    }
    final prefix = isCredit ? '+' : '-';
    return '$prefix\$${amount.toStringAsFixed(2)}';
  }

  Color get amountColor {
    if (isReserved) {
      return const Color(0xFFCA8A04);
    }
    return isCredit ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
  }

  String get displayTitle {
    switch (transactionType.toLowerCase()) {
      case 'registration_reward':
        return 'Registration Reward';
      case 'provider_referral_reward':
        return 'Referral Reward';
      case 'seeker_first_task_cashback':
        return 'First Task Cashback';
      case 'seeker_referral_cashback':
        return 'Referral Cashback';
      case 'reward_activation':
        return isCredit ? 'Reward Activated' : 'Reward Cleared';
      case 'cashback_reservation':
        return 'Cashback Reserved';
      case 'cashback_reservation_release':
        return 'Reservation Released';
      case 'cashback_redemption':
        return 'Cashback Redeemed';
      case 'provider_withdrawal':
        return 'Provider Withdrawal';
      case 'reward_reversal':
        return 'Reward Reversal';
      case 'refund_adjustment':
        return 'Refund Adjustment';
      case 'admin_adjustment':
        return 'Admin Adjustment';
      default:
        if (transactionType.isEmpty) return 'Wallet Transaction';
        return transactionType
            .split('_')
            .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
            .join(' ');
    }
  }

  /// Relatable, user-friendly status badge label replacing raw balanceBucket
  String get userFriendlyStatus {
    final txType = transactionType.toLowerCase();
    final st = status.toLowerCase();
    final bucket = balanceBucket?.toLowerCase() ?? '';

    // 1. Withdrawal transactions
    if (txType == 'provider_withdrawal') {
      if (st == 'completed') return 'Withdrawn';
      if (st == 'pending') return 'Processing Withdrawal';
      if (st == 'failed') return 'Withdrawal Failed';
      return 'Withdrawal';
    }

    // 2. Reward Activation
    if (txType == 'reward_activation') {
      if (isCredit) return 'Available';
      return 'Cleared from Pending';
    }

    // 3. Rewards earned (registration or referral)
    if (txType == 'registration_reward' ||
        txType == 'provider_referral_reward' ||
        txType == 'seeker_first_task_cashback' ||
        txType == 'seeker_referral_cashback') {
      if (bucket == 'pending') {
        return 'Pending Clearance';
      }
      if (bucket == 'available') {
        return 'Available';
      }
      if (st == 'completed') {
        return 'Earned';
      }
      return 'Pending';
    }

    // 4. Cashback Reservation / Redemption
    if (txType == 'cashback_reservation') return 'Pending';
    if (txType == 'cashback_reservation_release') return 'Released';
    if (txType == 'cashback_redemption') return 'Redeemed';

    // 5. Adjustments / Reversals
    if (txType == 'reward_reversal') return 'Reversed';
    if (txType == 'refund_adjustment') return 'Refunded';
    if (txType == 'admin_adjustment') return 'Adjusted';

    // 6. Generic fallback based on status
    if (st == 'reserved') return 'Pending';
    if (st == 'completed') return 'Completed';
    if (st == 'pending') return 'Pending';
    if (st == 'failed') return 'Failed';
    if (st == 'reversed') return 'Reversed';
    if (st == 'cancelled') return 'Cancelled';

    return 'Completed';
  }

  Color get userFriendlyStatusColor {
    final s = userFriendlyStatus.toLowerCase();
    if (s.contains('withdrawn') ||
        s.contains('redeemed') ||
        s.contains('released') ||
        s.contains('cleared')) {
      return const Color(0xFF2563EB); // Blue
    }
    if (s.contains('available') ||
        s.contains('earned') ||
        s.contains('completed')) {
      return const Color(0xFF16A34A); // Green
    }
    if (s.contains('pending') || s.contains('processing')) {
      return const Color(0xFFD97706); // Amber
    }
    if (s.contains('reserved')) {
      return const Color(0xFFA16207); // Yellowish Gold
    }
    if (s.contains('failed') ||
        s.contains('reversed') ||
        s.contains('cancelled')) {
      return const Color(0xFFDC2626); // Red
    }
    return AppColors.textSecondary;
  }

  Color get userFriendlyStatusBgColor {
    final s = userFriendlyStatus.toLowerCase();
    if (s.contains('withdrawn') ||
        s.contains('redeemed') ||
        s.contains('released') ||
        s.contains('cleared')) {
      return const Color(0xFFEFF6FF); // Light Blue
    }
    if (s.contains('available') ||
        s.contains('earned') ||
        s.contains('completed')) {
      return const Color(0xFFE8F5E9); // Light Green
    }
    if (s.contains('pending') || s.contains('processing')) {
      return const Color(0xFFFEF3C7); // Light Amber
    }
    if (s.contains('reserved')) {
      return const Color(0xFFFEF9C3); // Light Yellow
    }
    if (s.contains('failed') ||
        s.contains('reversed') ||
        s.contains('cancelled')) {
      return const Color(0xFFFEE2E2); // Light Red
    }
    return const Color(0xFFF3F4F6); // Neutral Grey
  }

  // Deprecated backwards-compatible aliases
  String get displayBucket => userFriendlyStatus;
  String get rewardStatusLabel => userFriendlyStatus;
  String get taskStatusLabel => userFriendlyStatus;
  Color get bucketColor => userFriendlyStatusColor;
  Color get bucketBackgroundColor => userFriendlyStatusBgColor;
  Color get statusColor => userFriendlyStatusColor;
  Color get statusBackgroundColor => userFriendlyStatusBgColor;
}
