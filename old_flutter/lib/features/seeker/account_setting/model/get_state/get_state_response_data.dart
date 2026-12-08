class GetStateResponseData {
  final String value;
  final String label;

  const GetStateResponseData({required this.value, required this.label});

  factory GetStateResponseData.fromJson(Map<String, dynamic> json) {
    return GetStateResponseData(
      value: json['value'] as String,
      label: json['label'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'value': value, 'label': label};
}
