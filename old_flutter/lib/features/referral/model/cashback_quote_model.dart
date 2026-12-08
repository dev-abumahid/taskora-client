class CashbackQuoteResponse {
  final bool success;
  final int statusCode;
  final String message;
  final CashbackQuoteData data;
  final String? timestamp;

  const CashbackQuoteResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    this.timestamp,
  });

  factory CashbackQuoteResponse.fromJson(Map<String, dynamic> json) {
    return CashbackQuoteResponse(
      success: json['success'] as bool? ?? true,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 200,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? CashbackQuoteData.fromJson(json['data'] as Map<String, dynamic>)
          : json['data'] is Map
              ? CashbackQuoteData.fromJson(
                  Map<String, dynamic>.from(json['data'] as Map),
                )
              : const CashbackQuoteData(),
      timestamp: json['timestamp']?.toString(),
    );
  }
}

class CashbackQuoteData {
  final bool eligible;
  final String jobId;
  final double jobPrice;
  final double cashbackUsagePercent;
  final double maxCashbackAllowed;
  final double availableBalance;
  final double effectiveMaxCashback;
  final String currency;
  final String? reason;

  const CashbackQuoteData({
    this.eligible = false,
    this.jobId = '',
    this.jobPrice = 0.0,
    this.cashbackUsagePercent = 0.0,
    this.maxCashbackAllowed = 0.0,
    this.availableBalance = 0.0,
    this.effectiveMaxCashback = 0.0,
    this.currency = 'AUD',
    this.reason,
  });

  factory CashbackQuoteData.fromJson(Map<String, dynamic> json) {
    return CashbackQuoteData(
      eligible: json['eligible'] as bool? ?? false,
      jobId: json['jobId']?.toString() ?? '',
      jobPrice: (json['jobPrice'] as num?)?.toDouble() ?? 0.0,
      cashbackUsagePercent:
          (json['cashbackUsagePercent'] as num?)?.toDouble() ?? 0.0,
      maxCashbackAllowed:
          (json['maxCashbackAllowed'] as num?)?.toDouble() ?? 0.0,
      availableBalance: (json['availableBalance'] as num?)?.toDouble() ?? 0.0,
      effectiveMaxCashback:
          (json['effectiveMaxCashback'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency']?.toString() ?? 'AUD',
      reason: json['reason']?.toString(),
    );
  }

  /// Whether user actually has usable cashback for this job
  bool get canApplyCashback => eligible && effectiveMaxCashback > 0;

  /// Max amount that can be deducted for this job
  double get maxAllowedDiscount => effectiveMaxCashback;
}
