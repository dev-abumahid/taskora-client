class GetWorkInfoResponseData {
  final String? profileId;
  final String? businessName;
  final String? abn;
  final String? acn;

  GetWorkInfoResponseData({
    this.profileId,
    this.businessName,
    this.abn,
    this.acn,
  });

  factory GetWorkInfoResponseData.fromJson(Map<String, dynamic> json) {
    return GetWorkInfoResponseData(
      profileId: json['profileId'],
      businessName: json['businessName'],
      abn: json['abn'],
      acn: json['acn']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'profileId': profileId,
    'businessName': businessName,
    'abn': abn,
    'acn': acn,
  };
}
