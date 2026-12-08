class UpdateBidRequest {
  final String bidId;
  final double price;
  final String message;

  const UpdateBidRequest({
    required this.bidId,
    required this.price,
    required this.message,
  });

  Map<String, dynamic> toJson() => {'price': price, 'message': message};
}
