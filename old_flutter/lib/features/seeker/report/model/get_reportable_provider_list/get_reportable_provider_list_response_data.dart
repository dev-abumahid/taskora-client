class GetReportableProviderListResponseData {
  final String label;
  final String value;

  GetReportableProviderListResponseData({
    required this.label,
    required this.value,
  });

  factory GetReportableProviderListResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetReportableProviderListResponseData(
      label: json['label'] as String,
      value: json['value'] as String,
    );
  }
}
