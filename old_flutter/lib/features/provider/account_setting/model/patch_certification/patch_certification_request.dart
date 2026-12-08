class PatchCertificationRequest {
  final String id;
  final String? name;
  final String? licenseNumber;
  final String? licenseType;
  final String? state;
  final String? postcode;

  PatchCertificationRequest({
    required this.id,
    this.name,
    this.licenseNumber,
    this.licenseType,
    this.state,
    this.postcode,
  });

  Map<String, dynamic> toBodyJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (licenseNumber != null) data['licenseNumber'] = licenseNumber;
    if (licenseType != null) data['licenseType'] = licenseType;
    if (state != null) data['state'] = state;
    if (postcode != null) data['postcode'] = postcode;
    return data;
  }
}
