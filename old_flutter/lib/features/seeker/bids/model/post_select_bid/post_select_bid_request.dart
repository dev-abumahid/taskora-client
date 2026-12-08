class PostSelectBidRequest {
  final String jobID;
  final String bidID;

  const PostSelectBidRequest({required this.jobID, required this.bidID});

  Map<String, dynamic> toBodyJson() => {'bidId': bidID};
}
