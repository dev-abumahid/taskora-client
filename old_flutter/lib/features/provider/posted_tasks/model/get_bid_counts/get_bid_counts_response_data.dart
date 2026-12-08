class GetBidCountsResponseData {
  final int bidding;
  final int accepted;
  final int declined;

  const GetBidCountsResponseData({
    required this.bidding,
    required this.accepted,
    required this.declined,
  });

  factory GetBidCountsResponseData.fromJson(Map<String, dynamic> json) {
    return GetBidCountsResponseData(
      bidding: json['bidding'] as int? ?? 0,
      accepted: json['accepted'] as int? ?? 0,
      declined: json['declined'] as int? ?? 0,
    );
  }
}
