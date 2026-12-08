class ReferredUsersResponse {
  final bool success;
  final int statusCode;
  final String message;
  final ReferredUsersData data;

  const ReferredUsersResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory ReferredUsersResponse.fromJson(Map<String, dynamic> json) {
    return ReferredUsersResponse(
      success: json['success'] as bool? ?? false,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 200,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null && json['data'] is Map
          ? ReferredUsersData.fromJson(
              (json['data'] as Map).map((k, v) => MapEntry(k.toString(), v)),
            )
          : const ReferredUsersData(items: [], total: 0, page: 1, limit: 20, totalPages: 1),
    );
  }
}

class ReferredUsersData {
  final List<ReferredUserItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const ReferredUsersData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory ReferredUsersData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return ReferredUsersData(
      items: rawItems
          .whereType<Map>()
          .map((m) => ReferredUserItem.fromJson(
                m.map((k, v) => MapEntry(k.toString(), v)),
              ))
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}

class ReferredUserItem {
  final String id;
  final String status; // 'registered', 'qualified', 'rejected', 'fraud_flagged'
  final String referredRole; // 'provider', 'seeker'
  final DateTime? registeredAt;
  final DateTime? qualifiedAt;
  final ReferredUserInfo? referredUser;
  final List<dynamic> rewards;

  const ReferredUserItem({
    required this.id,
    required this.status,
    required this.referredRole,
    this.registeredAt,
    this.qualifiedAt,
    this.referredUser,
    this.rewards = const [],
  });

  factory ReferredUserItem.fromJson(Map<String, dynamic> json) {
    return ReferredUserItem(
      id: (json['id'] ?? json['_id'])?.toString() ?? '',
      status: json['status']?.toString() ?? 'registered',
      referredRole: json['referredRole']?.toString() ?? '',
      registeredAt: json['registeredAt'] != null
          ? DateTime.tryParse(json['registeredAt'].toString())
          : null,
      qualifiedAt: json['qualifiedAt'] != null
          ? DateTime.tryParse(json['qualifiedAt'].toString())
          : null,
      referredUser: json['referredUser'] != null && json['referredUser'] is Map
          ? ReferredUserInfo.fromJson(
              (json['referredUser'] as Map).map(
                (k, v) => MapEntry(k.toString(), v),
              ),
            )
          : null,
      rewards: json['rewards'] as List<dynamic>? ?? const [],
    );
  }

  String get displayName {
    final first = referredUser?.firstName?.trim() ?? '';
    if (first.isNotEmpty) return first;
    final email = referredUser?.maskedEmail?.trim() ?? '';
    if (email.isNotEmpty) return email;
    return 'Referred User';
  }

  String get initials {
    final name = displayName;
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }

  bool get isQualified => status.toLowerCase() == 'qualified';
  bool get isRegistered => status.toLowerCase() == 'registered';
  bool get isRejected => status.toLowerCase() == 'rejected';
  bool get isFraudFlagged => status.toLowerCase() == 'fraud_flagged';

  String get statusDisplay {
    switch (status.toLowerCase()) {
      case 'qualified':
        return 'Qualified';
      case 'registered':
        return 'Registered';
      case 'rejected':
        return 'Rejected';
      case 'fraud_flagged':
        return 'Flagged';
      default:
        return status.isNotEmpty
            ? status[0].toUpperCase() + status.substring(1)
            : 'Unknown';
    }
  }

  double get rewardEarned {
    if (rewards.isNotEmpty) {
      for (final r in rewards) {
        if (r is Map && r['amount'] != null) {
          final amt = r['amount'];
          if (amt is num) return amt.toDouble();
        }
      }
    }
    return 0.0;
  }
}

class ReferredUserInfo {
  final String? firstName;
  final String? maskedEmail;

  const ReferredUserInfo({
    this.firstName,
    this.maskedEmail,
  });

  factory ReferredUserInfo.fromJson(Map<String, dynamic> json) {
    return ReferredUserInfo(
      firstName: json['firstName']?.toString(),
      maskedEmail: json['maskedEmail']?.toString(),
    );
  }
}
