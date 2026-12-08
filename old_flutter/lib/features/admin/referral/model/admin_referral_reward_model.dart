class AdminRewardUserModel {
  final String id;
  final String email;
  final String role;
  final bool emailVerified;
  final String? referralCode;
  final bool isActive;
  final bool isSuspended;
  final String? createdAt;
  final String? updatedAt;

  const AdminRewardUserModel({
    required this.id,
    required this.email,
    required this.role,
    required this.emailVerified,
    this.referralCode,
    required this.isActive,
    required this.isSuspended,
    this.createdAt,
    this.updatedAt,
  });

  factory AdminRewardUserModel.fromJson(Map<String, dynamic> json) {
    return AdminRewardUserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? '',
      emailVerified: json['emailVerified'] as bool? ?? false,
      referralCode: json['referralCode'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      isSuspended: json['isSuspended'] as bool? ?? false,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'role': role,
        'emailVerified': emailVerified,
        'referralCode': referralCode,
        'isActive': isActive,
        'isSuspended': isSuspended,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}

class AdminRewardSettingsSnapshotModel {
  final String? id;
  final bool? enabled;
  final String? program;
  final String? currency;
  final double? referralReward;
  final double? registrationReward;
  final int? holdingPeriodDays;
  final double? minimumTaskAmount;
  final double? minimumWithdrawalAmount;
  final bool? withdrawalEnabled;
  final bool? unlimitedReferrals;
  final bool? requireSeekerReview;
  final double? cashbackUsagePercent;
  final int? velocityLimit24h;
  final List<String> eligibleTaskTypes;

  const AdminRewardSettingsSnapshotModel({
    this.id,
    this.enabled,
    this.program,
    this.currency,
    this.referralReward,
    this.registrationReward,
    this.holdingPeriodDays,
    this.minimumTaskAmount,
    this.minimumWithdrawalAmount,
    this.withdrawalEnabled,
    this.unlimitedReferrals,
    this.requireSeekerReview,
    this.cashbackUsagePercent,
    this.velocityLimit24h,
    this.eligibleTaskTypes = const [],
  });

  factory AdminRewardSettingsSnapshotModel.fromJson(Map<String, dynamic> json) {
    return AdminRewardSettingsSnapshotModel(
      id: json['id'] as String?,
      enabled: json['enabled'] as bool?,
      program: json['program'] as String?,
      currency: json['currency'] as String?,
      referralReward: (json['referralReward'] as num?)?.toDouble(),
      registrationReward: (json['registrationReward'] as num?)?.toDouble(),
      holdingPeriodDays: json['holdingPeriodDays'] as int?,
      minimumTaskAmount: (json['minimumTaskAmount'] as num?)?.toDouble(),
      minimumWithdrawalAmount:
          (json['minimumWithdrawalAmount'] as num?)?.toDouble(),
      withdrawalEnabled: json['withdrawalEnabled'] as bool?,
      unlimitedReferrals: json['unlimitedReferrals'] as bool?,
      requireSeekerReview: json['requireSeekerReview'] as bool?,
      cashbackUsagePercent:
          (json['cashbackUsagePercent'] as num?)?.toDouble(),
      velocityLimit24h: json['velocityLimit24h'] as int?,
      eligibleTaskTypes: (json['eligibleTaskTypes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}

class AdminRewardJobModel {
  final String id;
  final String? jobRef;
  final String? title;
  final String? description;
  final String? locationText;
  final double? budgetPrice;
  final double? totalBudget;
  final String currency;
  final String? type;
  final String? status;
  final String? serviceDuration;
  final String? startDate;
  final String? createdAt;

  const AdminRewardJobModel({
    required this.id,
    this.jobRef,
    this.title,
    this.description,
    this.locationText,
    this.budgetPrice,
    this.totalBudget,
    this.currency = 'AUD',
    this.type,
    this.status,
    this.serviceDuration,
    this.startDate,
    this.createdAt,
  });

  factory AdminRewardJobModel.fromJson(Map<String, dynamic> json) {
    return AdminRewardJobModel(
      id: json['id'] as String? ?? '',
      jobRef: json['jobRef'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      locationText: json['locationText'] as String?,
      budgetPrice: (json['budgetPrice'] as num?)?.toDouble(),
      totalBudget: (json['totalBudget'] as num?)?.toDouble(),
      currency: json['currency'] as String? ?? 'AUD',
      type: json['type'] as String?,
      status: json['status'] as String?,
      serviceDuration: json['serviceDuration'] as String?,
      startDate: json['startDate'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }
}

class AdminRewardPaymentModel {
  final String id;
  final double amount;
  final double platformFee;
  final double providerAmount;
  final String currency;
  final String? status;
  final String? method;
  final bool? isSubscription;
  final String? hostedInvoiceUrl;
  final String? createdAt;

  const AdminRewardPaymentModel({
    required this.id,
    this.amount = 0.0,
    this.platformFee = 0.0,
    this.providerAmount = 0.0,
    this.currency = 'AUD',
    this.status,
    this.method,
    this.isSubscription,
    this.hostedInvoiceUrl,
    this.createdAt,
  });

  factory AdminRewardPaymentModel.fromJson(Map<String, dynamic> json) {
    return AdminRewardPaymentModel(
      id: json['id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      platformFee: (json['platformFee'] as num?)?.toDouble() ?? 0.0,
      providerAmount: (json['providerAmount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'AUD',
      status: json['status'] as String?,
      method: json['method'] as String?,
      isSubscription: json['isSubscription'] as bool?,
      hostedInvoiceUrl: json['hostedInvoiceUrl'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }
}

class AdminRewardQualifyingJobModel {
  final String id;
  final String rewardId;
  final String jobId;
  final String? paymentId;
  final double countedAmount;
  final String? createdAt;
  final AdminRewardJobModel? job;
  final AdminRewardPaymentModel? payment;

  const AdminRewardQualifyingJobModel({
    required this.id,
    required this.rewardId,
    required this.jobId,
    this.paymentId,
    this.countedAmount = 0.0,
    this.createdAt,
    this.job,
    this.payment,
  });

  factory AdminRewardQualifyingJobModel.fromJson(Map<String, dynamic> json) {
    return AdminRewardQualifyingJobModel(
      id: json['id'] as String? ?? '',
      rewardId: json['rewardId'] as String? ?? '',
      jobId: json['jobId'] as String? ?? '',
      paymentId: json['paymentId'] as String?,
      countedAmount: (json['countedAmount'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['createdAt'] as String?,
      job: json['job'] != null
          ? AdminRewardJobModel.fromJson(json['job'] as Map<String, dynamic>)
          : null,
      payment: json['payment'] != null
          ? AdminRewardPaymentModel.fromJson(
              json['payment'] as Map<String, dynamic>)
          : null,
    );
  }
}

class AdminRewardFraudFlagModel {
  final String id;
  final String? userId;
  final String? referralId;
  final String? rewardId;
  final String? relatedUserId;
  final String rule;
  final String riskLevel;
  final String status;
  final Map<String, dynamic> details;
  final String? reviewedBy;
  final String? reviewedAt;
  final String? createdAt;

  const AdminRewardFraudFlagModel({
    required this.id,
    this.userId,
    this.referralId,
    this.rewardId,
    this.relatedUserId,
    required this.rule,
    this.riskLevel = 'medium',
    this.status = 'open',
    this.details = const {},
    this.reviewedBy,
    this.reviewedAt,
    this.createdAt,
  });

  factory AdminRewardFraudFlagModel.fromJson(Map<String, dynamic> json) {
    return AdminRewardFraudFlagModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String?,
      referralId: json['referralId'] as String?,
      rewardId: json['rewardId'] as String?,
      relatedUserId: json['relatedUserId'] as String?,
      rule: json['rule'] as String? ?? 'unknown',
      riskLevel: json['riskLevel'] as String? ?? 'medium',
      status: json['status'] as String? ?? 'open',
      details: json['details'] as Map<String, dynamic>? ?? const {},
      reviewedBy: json['reviewedBy'] as String?,
      reviewedAt: json['reviewedAt'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }
}

class AdminReferralRewardItemModel {
  final String id;
  final String createdAt;
  final String? updatedAt;
  final String userId;
  final String program; // 'provider' | 'seeker'
  final String rewardType;
  final String? referralId;
  final String? triggerJobId;
  final double thresholdAmount;
  final double qualifyingTotalAtCreation;
  final String? parentRewardId;
  final double amount;
  final String currency;
  final String status; // 'pending' | 'on_hold' | 'available' | 'redeemed' | 'withdrawn' | 'cancelled' | 'reversed' | 'rejected'
  final String? preHoldStatus;
  final String? settingsId;
  final AdminRewardSettingsSnapshotModel? settingsSnapshot;
  final int holdingPeriodDays;
  final String? availableAt;
  final String? activatedAt;
  final String? statusReason;
  final String? reviewedBy;
  final String? reviewedAt;
  final AdminRewardUserModel? user;
  final Map<String, dynamic>? referral;

  const AdminReferralRewardItemModel({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    required this.userId,
    required this.program,
    required this.rewardType,
    this.referralId,
    this.triggerJobId,
    this.thresholdAmount = 0.0,
    this.qualifyingTotalAtCreation = 0.0,
    this.parentRewardId,
    required this.amount,
    this.currency = 'AUD',
    required this.status,
    this.preHoldStatus,
    this.settingsId,
    this.settingsSnapshot,
    this.holdingPeriodDays = 0,
    this.availableAt,
    this.activatedAt,
    this.statusReason,
    this.reviewedBy,
    this.reviewedAt,
    this.user,
    this.referral,
  });

  factory AdminReferralRewardItemModel.fromJson(Map<String, dynamic> json) {
    return AdminReferralRewardItemModel(
      id: json['id'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String?,
      userId: json['userId'] as String? ?? '',
      program: json['program'] as String? ?? 'provider',
      rewardType: json['rewardType'] as String? ?? '',
      referralId: json['referralId'] as String?,
      triggerJobId: json['triggerJobId'] as String?,
      thresholdAmount:
          (json['thresholdAmount'] as num?)?.toDouble() ?? 0.0,
      qualifyingTotalAtCreation:
          (json['qualifyingTotalAtCreation'] as num?)?.toDouble() ?? 0.0,
      parentRewardId: json['parentRewardId'] as String?,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'AUD',
      status: json['status'] as String? ?? 'pending',
      preHoldStatus: json['preHoldStatus'] as String?,
      settingsId: json['settingsId'] as String?,
      settingsSnapshot: json['settingsSnapshot'] != null
          ? AdminRewardSettingsSnapshotModel.fromJson(
              json['settingsSnapshot'] as Map<String, dynamic>)
          : null,
      holdingPeriodDays: json['holdingPeriodDays'] as int? ?? 0,
      availableAt: json['availableAt'] as String?,
      activatedAt: json['activatedAt'] as String?,
      statusReason: json['statusReason'] as String?,
      reviewedBy: json['reviewedBy'] as String?,
      reviewedAt: json['reviewedAt'] as String?,
      user: json['user'] != null
          ? AdminRewardUserModel.fromJson(
              json['user'] as Map<String, dynamic>)
          : null,
      referral: json['referral'] as Map<String, dynamic>?,
    );
  }
}

class AdminReferralRewardsResponseModel {
  final List<AdminReferralRewardItemModel> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const AdminReferralRewardsResponseModel({
    this.items = const [],
    this.total = 0,
    this.page = 1,
    this.limit = 20,
    this.totalPages = 1,
  });

  factory AdminReferralRewardsResponseModel.fromJson(Map<String, dynamic> json) {
    final list = (json['items'] as List<dynamic>?)
            ?.map((e) =>
                AdminReferralRewardItemModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [];
    return AdminReferralRewardsResponseModel(
      items: list,
      total: json['total'] as int? ?? list.length,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 20,
      totalPages: json['totalPages'] as int? ?? 1,
    );
  }
}

class AdminRewardDetailModel {
  final AdminReferralRewardItemModel reward;
  final List<AdminRewardQualifyingJobModel> qualifyingJobs;
  final List<dynamic> disputes;
  final List<AdminRewardFraudFlagModel> fraudFlags;

  const AdminRewardDetailModel({
    required this.reward,
    this.qualifyingJobs = const [],
    this.disputes = const [],
    this.fraudFlags = const [],
  });

  factory AdminRewardDetailModel.fromJson(Map<String, dynamic> json) {
    final rewardMap = json['reward'] as Map<String, dynamic>? ?? {};
    final qualifyingJobsList = (json['qualifyingJobs'] as List<dynamic>?)
            ?.map((e) => AdminRewardQualifyingJobModel.fromJson(
                e as Map<String, dynamic>))
            .toList() ??
        const [];
    final disputesList = json['disputes'] as List<dynamic>? ?? const [];
    final fraudFlagsList = (json['fraudFlags'] as List<dynamic>?)
            ?.map((e) =>
                AdminRewardFraudFlagModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [];

    return AdminRewardDetailModel(
      reward: AdminReferralRewardItemModel.fromJson(rewardMap),
      qualifyingJobs: qualifyingJobsList,
      disputes: disputesList,
      fraudFlags: fraudFlagsList,
    );
  }
}
