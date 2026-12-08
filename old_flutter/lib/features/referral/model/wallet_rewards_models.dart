import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';

class WalletRewardsResponse {
  final bool success;
  final int statusCode;
  final String message;
  final WalletRewardsData data;
  final String? timestamp;

  const WalletRewardsResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    this.timestamp,
  });

  factory WalletRewardsResponse.fromJson(Map<String, dynamic> json) {
    return WalletRewardsResponse(
      success: json['success'] as bool? ?? false,
      statusCode: json['statusCode'] as int? ?? 200,
      message: json['message'] as String? ?? '',
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? WalletRewardsData.fromJson(json['data'] as Map<String, dynamic>)
          : const WalletRewardsData(
              items: [],
              total: 0,
              page: 1,
              limit: 20,
              totalPages: 1,
            ),
      timestamp: json['timestamp'] as String?,
    );
  }
}

class WalletRewardsData {
  final List<WalletRewardItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const WalletRewardsData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory WalletRewardsData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return WalletRewardsData(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(WalletRewardItem.fromJson)
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}

class WalletRewardItem {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String userId;
  final String program; // 'provider' or 'seeker'
  final String rewardType; // 'provider_registration_reward', 'provider_referral_reward', etc.
  final String? referralId;
  final String? triggerJobId;
  final num? thresholdAmount;
  final num? qualifyingTotalAtCreation;
  final String? parentRewardId;
  final num amount;
  final String currency;
  final String status; // 'on_hold', 'available', 'pending', 'paid', 'cancelled', 'reversed'
  final String? preHoldStatus;
  final String? settingsId;
  final RewardSettingsSnapshot? settingsSnapshot;
  final int? holdingPeriodDays;
  final DateTime? availableAt;
  final DateTime? activatedAt;
  final String? statusReason;
  final String? description;
  final String? reviewedBy;
  final DateTime? reviewedAt;

  const WalletRewardItem({
    required this.id,
    this.createdAt,
    this.updatedAt,
    required this.userId,
    required this.program,
    required this.rewardType,
    this.referralId,
    this.triggerJobId,
    this.thresholdAmount,
    this.qualifyingTotalAtCreation,
    this.parentRewardId,
    this.amount = 0,
    this.currency = 'AUD',
    required this.status,
    this.preHoldStatus,
    this.settingsId,
    this.settingsSnapshot,
    this.holdingPeriodDays,
    this.availableAt,
    this.activatedAt,
    this.statusReason,
    this.description,
    this.reviewedBy,
    this.reviewedAt,
  });

  factory WalletRewardItem.fromJson(Map<String, dynamic> json) {
    return WalletRewardItem(
      id: json['id']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
      userId: json['userId']?.toString() ?? '',
      program: json['program']?.toString() ?? '',
      rewardType: json['rewardType']?.toString() ?? '',
      referralId: json['referralId']?.toString(),
      triggerJobId: json['triggerJobId']?.toString(),
      thresholdAmount: json['thresholdAmount'] as num?,
      qualifyingTotalAtCreation: json['qualifyingTotalAtCreation'] as num?,
      parentRewardId: json['parentRewardId']?.toString(),
      amount: (json['amount'] as num?) ?? 0,
      currency: json['currency']?.toString() ?? 'AUD',
      status: json['status']?.toString() ?? 'pending',
      preHoldStatus: json['preHoldStatus']?.toString(),
      settingsId: json['settingsId']?.toString(),
      settingsSnapshot: json['settingsSnapshot'] != null &&
              json['settingsSnapshot'] is Map<String, dynamic>
          ? RewardSettingsSnapshot.fromJson(
              json['settingsSnapshot'] as Map<String, dynamic>,
            )
          : null,
      holdingPeriodDays: (json['holdingPeriodDays'] as num?)?.toInt(),
      availableAt: json['availableAt'] != null
          ? DateTime.tryParse(json['availableAt'].toString())
          : null,
      activatedAt: json['activatedAt'] != null
          ? DateTime.tryParse(json['activatedAt'].toString())
          : null,
      statusReason: json['statusReason']?.toString(),
      description: json['description']?.toString(),
      reviewedBy: json['reviewedBy']?.toString(),
      reviewedAt: json['reviewedAt'] != null
          ? DateTime.tryParse(json['reviewedAt'].toString())
          : null,
    );
  }

  /// Whether this is a registration reward
  bool get isRegistration =>
      rewardType.contains('registration') || rewardType.contains('first_task');

  /// Title for display derived directly from rewardType
  String get displayTitle {
    if (rewardType.isEmpty) return 'Reward';
    return rewardType
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  /// Subtitle for display
  String? get displaySubtitle => cleanDescription;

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
    if (triggerJobId != null && triggerJobId!.isNotEmpty) {
      desc = desc.replaceAll(triggerJobId!, '').trim();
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

  /// Status badge label
  String get statusDisplayLabel {
    switch (status.toLowerCase()) {
      case 'available':
        return program.toLowerCase() == 'seeker' ? 'Available' : 'Withdrawable';
      case 'on_hold':
        return 'On Hold';
      case 'pending':
      case 'reserved':
        return 'Pending';
      case 'redeemed':
        return 'Redeemed';
      case 'withdrawn':
        return 'Withdrawn';
      case 'paid':
        return 'Paid';
      case 'reversed':
        return 'Reversed';
      case 'cancelled':
        return 'Cancelled';
      case 'rejected':
        return 'Rejected';
      default:
        return status.replaceAll('_', ' ');
    }
  }

  /// Formats statusReason removing underscores and cleaning up text
  String? get displayStatusReason {
    if (statusReason == null || statusReason!.trim().isEmpty) return null;
    return statusReason!.replaceAll('_', ' ').trim();
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'available':
        return AppColors.success;
      case 'on_hold':
        return const Color(0xFFEA580C);
      case 'pending':
      case 'reserved':
        return const Color(0xFFD97706);
      case 'redeemed':
        return const Color(0xFF4F46E5);
      case 'withdrawn':
      case 'paid':
        return const Color(0xFF2563EB);
      case 'reversed':
      case 'cancelled':
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  Color get statusBackgroundColor {
    switch (status.toLowerCase()) {
      case 'available':
        return const Color(0xFFE8F5E9);
      case 'on_hold':
        return const Color(0xFFFFF7ED);
      case 'pending':
      case 'reserved':
        return const Color(0xFFFEF3C7);
      case 'redeemed':
        return const Color(0xFFEEF2FF);
      case 'withdrawn':
      case 'paid':
        return const Color(0xFFEFF6FF);
      case 'reversed':
      case 'cancelled':
      case 'rejected':
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFFF3F4F6);
    }
  }

  bool get isAvailable => status.toLowerCase() == 'available';
  bool get isOnHold => status.toLowerCase() == 'on_hold';
  Color get amountColor => const Color(0xFF16A34A);
}

class RewardSettingsSnapshot {
  final String? id;
  final bool? enabled;
  final String? program;
  final String? currency;
  final num? referralReward;
  final String? programLiveFrom;
  final int? velocityLimit24h;
  final List<String> eligibleTaskTypes;
  final int? holdingPeriodDays;
  final num? minimumTaskAmount;
  final bool? withdrawalEnabled;
  final num? registrationReward;
  final bool? unlimitedReferrals;
  final bool? requireSeekerReview;
  final num? cashbackUsagePercent;
  final int? maxSuccessfulReferrals;
  final num? minimumWithdrawalAmount;
  final int? qualificationWindowDays;

  const RewardSettingsSnapshot({
    this.id,
    this.enabled,
    this.program,
    this.currency,
    this.referralReward,
    this.programLiveFrom,
    this.velocityLimit24h,
    this.eligibleTaskTypes = const [],
    this.holdingPeriodDays,
    this.minimumTaskAmount,
    this.withdrawalEnabled,
    this.registrationReward,
    this.unlimitedReferrals,
    this.requireSeekerReview,
    this.cashbackUsagePercent,
    this.maxSuccessfulReferrals,
    this.minimumWithdrawalAmount,
    this.qualificationWindowDays,
  });

  factory RewardSettingsSnapshot.fromJson(Map<String, dynamic> json) {
    return RewardSettingsSnapshot(
      id: json['id']?.toString(),
      enabled: json['enabled'] as bool?,
      program: json['program']?.toString(),
      currency: json['currency']?.toString(),
      referralReward: json['referralReward'] as num?,
      programLiveFrom: json['programLiveFrom']?.toString(),
      velocityLimit24h: (json['velocityLimit24h'] as num?)?.toInt(),
      eligibleTaskTypes: (json['eligibleTaskTypes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      holdingPeriodDays: (json['holdingPeriodDays'] as num?)?.toInt(),
      minimumTaskAmount: json['minimumTaskAmount'] as num?,
      withdrawalEnabled: json['withdrawalEnabled'] as bool?,
      registrationReward: json['registrationReward'] as num?,
      unlimitedReferrals: json['unlimitedReferrals'] as bool?,
      requireSeekerReview: json['requireSeekerReview'] as bool?,
      cashbackUsagePercent: json['cashbackUsagePercent'] as num?,
      maxSuccessfulReferrals: (json['maxSuccessfulReferrals'] as num?)?.toInt(),
      minimumWithdrawalAmount: json['minimumWithdrawalAmount'] as num?,
      qualificationWindowDays:
          (json['qualificationWindowDays'] as num?)?.toInt(),
    );
  }
}
