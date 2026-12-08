class RefundRequest {
  final String id;
  final String jobTitle;
  final String clientName;
  final String reason;
  final double amount;
  final String status;
  final DateTime createdAt;

  RefundRequest({
    required this.id,
    required this.jobTitle,
    required this.clientName,
    required this.reason,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  factory RefundRequest.fromJson(Map<String, dynamic> json) {
    return RefundRequest(
      id: json['id'],
      jobTitle: json['jobTitle'],
      clientName: json['clientName'],
      reason: json['reason'],
      amount: (json['amount'] as num).toDouble(),
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class GetRefundRequestsResponseData {
  final List<RefundRequest> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  GetRefundRequestsResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetRefundRequestsResponseData.fromJson(Map<String, dynamic> json) {
    return GetRefundRequestsResponseData(
      items: (json['items'] as List)
          .map((i) => RefundRequest.fromJson(i))
          .toList(),
      total: json['total'],
      page: json['page'],
      limit: json['limit'],
      totalPages: json['totalPages'],
    );
  }
}
