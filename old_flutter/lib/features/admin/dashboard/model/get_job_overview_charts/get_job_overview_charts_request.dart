class GetJobOverviewChartsRequest {
  final int year;

  const GetJobOverviewChartsRequest({required this.year});

  Map<String, dynamic> toBodyJson() => {'year': year};
}
