class SubmitBidRequest {
  final String jobId;
  final double price;
  final String message;

  const SubmitBidRequest({
    required this.jobId,
    required this.price,
    required this.message,
  });

  Map<String, dynamic> toJson() => {'price': price, 'message': message};
}
