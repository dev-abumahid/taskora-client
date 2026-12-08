class PostWorkInfoRequest {
  final String? businessName;
  final String? abn;
  final String? acn;

  PostWorkInfoRequest({this.businessName, this.abn, this.acn});

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (businessName != null) map['businessName'] = businessName;
    if (abn != null) map['abn'] = abn;
    if (acn != null) map['acn'] = acn;
    return map;
  }
}
