class CertificationListItem {
  final String id;
  final String providerId;
  final String? providerAvatarUrl;
  final String? providerName;
  final DateTime? submittedOn;

  CertificationListItem({
    required this.id,
    required this.providerId,
    this.providerAvatarUrl,
    this.providerName,
    this.submittedOn,
  });

  factory CertificationListItem.fromJson(Map<String, dynamic> json) {
    return CertificationListItem(
      id: json['id'] as String? ?? '',
      providerId: json['providerId'] as String? ?? '',
      providerAvatarUrl: json['providerAvatarUrl']?.toString(),
      providerName: json['providerName']?.toString(),
      submittedOn: json['submittedOn'] != null
          ? DateTime.tryParse(json['submittedOn'].toString())
          : null,
    );
  }
}

class CertificationDetails {
  final String id;
  final String? name;
  final String? licenseNumber;
  final String? licenseType;
  final String? state;
  final String? postcode;
  final String status;
  final bool isVerified;
  final DateTime? submittedOn;

  CertificationDetails({
    required this.id,
    this.name,
    this.licenseNumber,
    this.licenseType,
    this.state,
    this.postcode,
    required this.status,
    required this.isVerified,
    this.submittedOn,
  });

  factory CertificationDetails.fromJson(Map<String, dynamic> json) {
    return CertificationDetails(
      id: json['id'] as String? ?? '',
      name: json['name']?.toString(),
      licenseNumber: json['licenseNumber']?.toString(),
      licenseType: json['licenseType']?.toString(),
      state: json['state']?.toString(),
      postcode: json['postcode']?.toString(),
      status: json['status'] as String? ?? 'pending',
      isVerified: json['isVerified'] as bool? ?? false,
      submittedOn: json['submittedOn'] != null
          ? DateTime.tryParse(json['submittedOn'].toString())
          : null,
    );
  }
}
