class WalletAdjustableUser {
  final String id;
  final String name;
  final String? email;
  final String? category;
  final String role; // 'provider' or 'seeker'
  final String status;
  final num? totalEarnings;
  final int? totalJobs;
  final String? currency;
  final String? verificationStatus;

  const WalletAdjustableUser({
    required this.id,
    required this.name,
    this.email,
    this.category,
    required this.role,
    this.status = 'active',
    this.totalEarnings,
    this.totalJobs,
    this.currency,
    this.verificationStatus,
  });

  String get displaySubtitle {
    if (email != null && email!.isNotEmpty) return email!;
    if (category != null && category!.isNotEmpty) return category!;
    return role == 'provider' ? 'Service Provider' : 'Service Seeker';
  }

  factory WalletAdjustableUser.fromProviderJson(Map<String, dynamic> json) {
    return WalletAdjustableUser(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unnamed Provider',
      category: json['category'] as String?,
      role: 'provider',
      status: json['status'] as String? ?? 'active',
      totalEarnings: json['totalEarnings'] as num?,
      currency: json['currency'] as String? ?? 'AUD',
      verificationStatus: json['verificationStatus'] as String?,
    );
  }

  factory WalletAdjustableUser.fromSeekerJson(Map<String, dynamic> json) {
    return WalletAdjustableUser(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unnamed Seeker',
      email: json['email'] as String?,
      role: 'seeker',
      status: json['status'] as String? ?? 'active',
      totalJobs: json['totalJobs'] as int?,
    );
  }
}

class WalletAdjustmentRequest {
  final String walletType; // 'provider_rewards' or 'seeker_cashback'
  final String direction; // 'credit' or 'debit'
  final String balanceBucket; // 'pending', 'available', 'reserved'
  final double amount;
  final String reason;

  const WalletAdjustmentRequest({
    required this.walletType,
    required this.direction,
    required this.balanceBucket,
    required this.amount,
    required this.reason,
  });

  Map<String, dynamic> toJson() => {
    'walletType': walletType,
    'direction': direction,
    'balanceBucket': balanceBucket,
    'amount': amount,
    'reason': reason,
  };
}
