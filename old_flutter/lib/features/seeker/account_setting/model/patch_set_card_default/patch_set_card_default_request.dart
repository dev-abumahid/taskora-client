class PatchSetCardDefaultRequest {
  final String cardID;
  final bool isDefault;

  PatchSetCardDefaultRequest({required this.cardID, this.isDefault = true});

  Map<String, dynamic> toBodyJson() => {'is_default': isDefault};
}
