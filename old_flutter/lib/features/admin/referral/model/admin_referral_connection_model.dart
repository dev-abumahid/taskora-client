class AdminReferralProfileModel {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final bool phoneVerified;
  final String? avatarUrl;
  final String? dateOfBirth;
  final String? streetAddress;
  final String? suburb;
  final String? state;
  final String? postcode;
  final String? country;

  const AdminReferralProfileModel({
    this.id,
    this.firstName,
    this.lastName,
    this.phone,
    this.phoneVerified = false,
    this.avatarUrl,
    this.dateOfBirth,
    this.streetAddress,
    this.suburb,
    this.state,
    this.postcode,
    this.country,
  });

  String get fullName {
    final fn = firstName?.trim() ?? '';
    final ln = lastName?.trim() ?? '';
    if (fn.isEmpty && ln.isEmpty) return 'Unnamed User';
    if (ln.isEmpty) return fn;
    if (fn.isEmpty) return ln;
    return '$fn $ln';
  }

  factory AdminReferralProfileModel.fromJson(Map<String, dynamic> json) {
    return AdminReferralProfileModel(
      id: json['id'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      phone: json['phone'] as String?,
      phoneVerified: json['phoneVerified'] as bool? ?? false,
      avatarUrl: json['avatarUrl'] as String?,
      dateOfBirth: json['date_of_birth'] as String?,
      streetAddress: json['streetAddress'] as String?,
      suburb: json['suburb'] as String?,
      state: json['state'] as String?,
      postcode: json['postcode'] as String?,
      country: json['country'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (firstName != null) 'firstName': firstName,
        if (lastName != null) 'lastName': lastName,
        if (phone != null) 'phone': phone,
        'phoneVerified': phoneVerified,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
        if (streetAddress != null) 'streetAddress': streetAddress,
        if (suburb != null) 'suburb': suburb,
        if (state != null) 'state': state,
        if (postcode != null) 'postcode': postcode,
        if (country != null) 'country': country,
      };
}

class AdminReferralPartyUserModel {
  final String id;
  final String email;
  final String role;
  final bool emailVerified;
  final String? referralCode;
  final bool isActive;
  final bool isSuspended;
  final String? createdAt;
  final String? updatedAt;
  final AdminReferralProfileModel? profile;

  const AdminReferralPartyUserModel({
    required this.id,
    required this.email,
    required this.role,
    required this.emailVerified,
    this.referralCode,
    required this.isActive,
    required this.isSuspended,
    this.createdAt,
    this.updatedAt,
    this.profile,
  });

  factory AdminReferralPartyUserModel.fromJson(Map<String, dynamic> json) {
    return AdminReferralPartyUserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? '',
      emailVerified: json['emailVerified'] as bool? ?? false,
      referralCode: json['referralCode'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      isSuspended: json['isSuspended'] as bool? ?? false,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      profile: json['profile'] is Map<String, dynamic>
          ? AdminReferralProfileModel.fromJson(
              json['profile'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'role': role,
        'emailVerified': emailVerified,
        if (referralCode != null) 'referralCode': referralCode,
        'isActive': isActive,
        'isSuspended': isSuspended,
        if (createdAt != null) 'createdAt': createdAt,
        if (updatedAt != null) 'updatedAt': updatedAt,
        if (profile != null) 'profile': profile!.toJson(),
      };
}

class AdminReferralItemModel {
  final String id;
  final String createdAt;
  final String updatedAt;
  final String? referrerUserId;
  final String referredUserId;
  final String? referrerRole;
  final String? referredRole;
  final String referralCode;
  final String source;
  final String status;
  final String? rejectionReason;
  final String? qualifiedAt;
  final String? registeredAt;
  final AdminReferralPartyUserModel? referrer;
  final AdminReferralPartyUserModel? referred;

  const AdminReferralItemModel({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.referrerUserId,
    required this.referredUserId,
    this.referrerRole,
    this.referredRole,
    required this.referralCode,
    required this.source,
    required this.status,
    this.rejectionReason,
    this.qualifiedAt,
    this.registeredAt,
    this.referrer,
    this.referred,
  });

  factory AdminReferralItemModel.fromJson(Map<String, dynamic> json) {
    return AdminReferralItemModel(
      id: json['id'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
      referrerUserId: json['referrerUserId'] as String?,
      referredUserId: json['referredUserId'] as String? ?? '',
      referrerRole: json['referrerRole'] as String?,
      referredRole: json['referredRole'] as String?,
      referralCode: json['referralCode'] as String? ?? '',
      source: json['source'] as String? ?? 'link',
      status: json['status'] as String? ?? 'registered',
      rejectionReason: json['rejectionReason'] as String?,
      qualifiedAt: json['qualifiedAt'] as String?,
      registeredAt: json['registeredAt'] as String?,
      referrer: json['referrer'] is Map<String, dynamic>
          ? AdminReferralPartyUserModel.fromJson(
              json['referrer'] as Map<String, dynamic>)
          : null,
      referred: json['referred'] is Map<String, dynamic>
          ? AdminReferralPartyUserModel.fromJson(
              json['referred'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        if (referrerUserId != null) 'referrerUserId': referrerUserId,
        'referredUserId': referredUserId,
        if (referrerRole != null) 'referrerRole': referrerRole,
        if (referredRole != null) 'referredRole': referredRole,
        'referralCode': referralCode,
        'source': source,
        'status': status,
        if (rejectionReason != null) 'rejectionReason': rejectionReason,
        if (qualifiedAt != null) 'qualifiedAt': qualifiedAt,
        if (registeredAt != null) 'registeredAt': registeredAt,
        if (referrer != null) 'referrer': referrer!.toJson(),
        if (referred != null) 'referred': referred!.toJson(),
      };
}

class AdminReferralListResponseModel {
  final List<AdminReferralItemModel> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const AdminReferralListResponseModel({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory AdminReferralListResponseModel.fromJson(Map<String, dynamic> json) {
    final list = (json['items'] as List<dynamic>? ?? [])
        .map((e) => AdminReferralItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return AdminReferralListResponseModel(
      items: list,
      total: json['total'] as int? ?? list.length,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 10,
      totalPages: json['totalPages'] as int? ?? 1,
    );
  }
}
