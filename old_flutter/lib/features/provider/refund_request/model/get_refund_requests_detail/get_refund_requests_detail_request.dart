class GetRefundRequestsDetailsRequest {
  final String id;

  const GetRefundRequestsDetailsRequest({required this.id});

  Map<String, dynamic> toJson() {
    return {'id': id};
  }
}
