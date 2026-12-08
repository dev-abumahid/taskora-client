class PostCertificationRequest {
  final String name;
  final String licenseNumber;
  final String licenseType;
  final String state;
  final String postcode;

  PostCertificationRequest({
    required this.name,
    required this.licenseNumber,
    required this.licenseType,
    required this.state,
    required this.postcode,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['licenseNumber'] = licenseNumber;
    data['licenseType'] = licenseType;
    data['state'] = state;
    data['postcode'] = postcode;
    return data;
  }
}
