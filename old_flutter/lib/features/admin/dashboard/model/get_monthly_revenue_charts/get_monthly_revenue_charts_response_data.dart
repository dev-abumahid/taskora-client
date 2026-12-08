// =========================================================================
// ITEM MODEL
// =========================================================================
class MonthlyRevenueItem {
  final String month;
  final double value;

  const MonthlyRevenueItem({required this.month, required this.value});

  factory MonthlyRevenueItem.fromJson(Map<String, dynamic> json) {
    return MonthlyRevenueItem(
      month: json['month'] as String? ?? '',
      value: (json['value'] as num? ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'month': month, 'value': value};
  }
}

// =========================================================================
// RESPONSE DATA MODEL
// =========================================================================
class GetMonthlyRevenueChartsResponseData {
  final int year;
  final List<MonthlyRevenueItem> monthlyRevenue;
  final double revenueChangePercent;

  const GetMonthlyRevenueChartsResponseData({
    required this.year,
    required this.monthlyRevenue,
    required this.revenueChangePercent,
  });

  factory GetMonthlyRevenueChartsResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetMonthlyRevenueChartsResponseData(
      year: json['year'] as int? ?? DateTime.now().year,
      monthlyRevenue: (json['monthlyRevenue'] as List? ?? [])
          .map((i) => MonthlyRevenueItem.fromJson(i as Map<String, dynamic>))
          .toList(),
      revenueChangePercent: (json['revenueChangePercent'] as num? ?? 0.0)
          .toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'year': year,
      'monthlyRevenue': monthlyRevenue.map((i) => i.toJson()).toList(),
      'revenueChangePercent': revenueChangePercent,
    };
  }
}
