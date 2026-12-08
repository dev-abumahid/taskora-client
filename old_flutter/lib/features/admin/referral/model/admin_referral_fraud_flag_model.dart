import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_reward_model.dart';

class AdminFraudFlagDetailsModel {
  final String? matchedField;
  final List<String> matchedFields;
  final String? resolutionNote;
  final Map<String, dynamic> raw;

  const AdminFraudFlagDetailsModel({
    this.matchedField,
    this.matchedFields = const [],
    this.resolutionNote,
    this.raw = const {},
  });

  factory AdminFraudFlagDetailsModel.fromJson(Map<String, dynamic> json) {
    List<String> parsedFields = [];
    if (json['matchedFields'] is List) {
      parsedFields = (json['matchedFields'] as List)
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return AdminFraudFlagDetailsModel(
      matchedField: json['matchedField'] as String?,
      matchedFields: parsedFields,
      resolutionNote: json['resolutionNote'] as String?,
      raw: Map<String, dynamic>.from(json),
    );
  }

  List<String> get allMatchedFields {
    final set = <String>{};
    if (matchedField != null && matchedField!.trim().isNotEmpty) {
      set.add(matchedField!.trim());
    }
    set.addAll(matchedFields);
    return set.toList();
  }

  Map<String, dynamic> toJson() => {
        if (matchedField != null) 'matchedField': matchedField,
        if (matchedFields.isNotEmpty) 'matchedFields': matchedFields,
        if (resolutionNote != null) 'resolutionNote': resolutionNote,
        ...raw,
      };
}

class AdminReferralFraudFlagItemModel {
  final String id;
  final String createdAt;
  final String updatedAt;
  final String userId;
  final String? referralId;
  final String? rewardId;
  final String? relatedUserId;
  final String rule;
  final String riskLevel;
  final String status;
  final AdminFraudFlagDetailsModel? details;
  final String? reviewedBy;
  final String? reviewedAt;
  final AdminRewardUserModel? user;
  final AdminRewardUserModel? relatedUser;

  const AdminReferralFraudFlagItemModel({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
    this.referralId,
    this.rewardId,
    this.relatedUserId,
    required this.rule,
    required this.riskLevel,
    required this.status,
    this.details,
    this.reviewedBy,
    this.reviewedAt,
    this.user,
    this.relatedUser,
  });

  factory AdminReferralFraudFlagItemModel.fromJson(Map<String, dynamic> json) {
    return AdminReferralFraudFlagItemModel(
      id: json['id'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      referralId: json['referralId'] as String?,
      rewardId: json['rewardId'] as String?,
      relatedUserId: json['relatedUserId'] as String?,
      rule: json['rule'] as String? ?? '',
      riskLevel: json['riskLevel'] as String? ?? 'medium',
      status: json['status'] as String? ?? 'open',
      details: json['details'] is Map<String, dynamic>
          ? AdminFraudFlagDetailsModel.fromJson(
              json['details'] as Map<String, dynamic>)
          : null,
      reviewedBy: json['reviewedBy'] as String?,
      reviewedAt: json['reviewedAt'] as String?,
      user: json['user'] is Map<String, dynamic>
          ? AdminRewardUserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      relatedUser: json['relatedUser'] is Map<String, dynamic>
          ? AdminRewardUserModel.fromJson(
              json['relatedUser'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'userId': userId,
        'referralId': referralId,
        'rewardId': rewardId,
        'relatedUserId': relatedUserId,
        'rule': rule,
        'riskLevel': riskLevel,
        'status': status,
        if (details != null) 'details': details!.toJson(),
        if (reviewedBy != null) 'reviewedBy': reviewedBy,
        if (reviewedAt != null) 'reviewedAt': reviewedAt,
        if (user != null) 'user': user!.toJson(),
        if (relatedUser != null) 'relatedUser': relatedUser!.toJson(),
      };
}

class AdminReferralFraudFlagResponseModel {
  final List<AdminReferralFraudFlagItemModel> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const AdminReferralFraudFlagResponseModel({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory AdminReferralFraudFlagResponseModel.fromJson(
      Map<String, dynamic> json) {
    final list = (json['items'] as List<dynamic>? ?? [])
        .map((e) =>
            AdminReferralFraudFlagItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return AdminReferralFraudFlagResponseModel(
      items: list,
      total: json['total'] as int? ?? list.length,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 10,
      totalPages: json['totalPages'] as int? ?? 1,
    );
  }
}
