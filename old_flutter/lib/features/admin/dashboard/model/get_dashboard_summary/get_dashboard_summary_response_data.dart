class GetDashboardSummaryResponseData {
  final DashboardMetricGroup user;
  final DashboardMetricGroup jobs;
  final DashboardMetricGroup revenue;
  final VerificationMetricGroup pendingVerifications;
  final String currency;

  const GetDashboardSummaryResponseData({
    required this.user,
    required this.jobs,
    required this.revenue,
    required this.pendingVerifications,
    required this.currency,
  });

  factory GetDashboardSummaryResponseData.fromJson(Map<String, dynamic> json) {
    return GetDashboardSummaryResponseData(
      user: DashboardMetricGroup.fromJson(
        json['user'] as Map<String, dynamic>? ?? {},
      ),
      jobs: DashboardMetricGroup.fromJson(
        json['jobs'] as Map<String, dynamic>? ?? {},
      ),
      revenue: DashboardMetricGroup.fromJson(
        json['revenue'] as Map<String, dynamic>? ?? {},
      ),
      pendingVerifications: VerificationMetricGroup.fromJson(
        json['pending_verifications'] as Map<String, dynamic>? ?? {},
      ),
      currency: json['currency'] as String? ?? "AUD",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'jobs': jobs.toJson(),
      'revenue': revenue.toJson(),
      'pending_verifications': pendingVerifications,
    };
  }
}

class DashboardMetricGroup {
  final num provider;
  final num seeker;
  final num total;

  const DashboardMetricGroup({
    required this.provider,
    required this.seeker,
    required this.total,
  });

  factory DashboardMetricGroup.fromJson(Map<String, dynamic> json) {
    return DashboardMetricGroup(
      provider: json['provider'] as num? ?? 0,
      seeker: json['seeker'] as num? ?? 0,
      total: json['total'] as num? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'provider': provider, 'seeker': seeker, 'total': total};
  }
}

class VerificationMetricGroup {
  final num total;
  final num pending;
  final num verified;

  const VerificationMetricGroup({
    required this.total,
    required this.pending,
    required this.verified,
  });

  factory VerificationMetricGroup.fromJson(Map<String, dynamic> json) {
    return VerificationMetricGroup(
      total: json['total'] as num? ?? 0,
      pending: json['pending'] as num? ?? 0,
      verified: json['verified'] as num? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'total': total, 'pending': pending, 'verified': verified};
  }
}
