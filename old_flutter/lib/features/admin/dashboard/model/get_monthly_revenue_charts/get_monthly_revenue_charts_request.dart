class GetMonthlyRevenueChartsRequest {
  final int year;

  const GetMonthlyRevenueChartsRequest({required this.year});

  Map<String, dynamic> toBodyJson() => {'year': year};
}
