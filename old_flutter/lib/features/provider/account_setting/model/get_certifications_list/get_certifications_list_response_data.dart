class GetCertificationsListResponseData {
  final String id;
  final String? name;
  final String? licenseNumber;
  final String? licenseType;
  final String? state;
  final String? postcode;

  GetCertificationsListResponseData({
    required this.id,
    this.name,
    this.licenseNumber,
    this.licenseType,
    this.state,
    this.postcode,
  });

  factory GetCertificationsListResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetCertificationsListResponseData(
      id: json['id'],
      name: json['name'],
      licenseNumber: json['licenseNumber'],
      licenseType: json['licenseType'],
      state: json['state'],
      postcode: json['postcode'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'licenseNumber': licenseNumber,
    'licenseType': licenseType,
    'state': state,
    'postcode': postcode,
  };
}
