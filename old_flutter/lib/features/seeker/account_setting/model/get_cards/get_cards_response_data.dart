class GetCardsResponseData {
  final String? cardId;
  final String? cardBrand;
  final String? last4;
  final String? expires;
  final bool? isDefaultCard;

  GetCardsResponseData({
    this.cardId,
    this.cardBrand,
    this.last4,
    this.expires,
    this.isDefaultCard,
  });

  factory GetCardsResponseData.fromJson(Map<String, dynamic> json) {
    return GetCardsResponseData(
      cardId: json['card_id'] as String?,
      cardBrand: json['card_brand'] as String?,
      last4: json['last4'] as String?,
      expires: json['expires'] as String?,
      isDefaultCard: json['is_default_card'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
    'card_id': cardId,
    'card_brand': cardBrand,
    'last4': last4,
    'expires': expires,
    'is_default_card': isDefaultCard,
  };
}
