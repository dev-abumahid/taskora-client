class GetRefundRequestsDetailResponseData {
  final String id;
  final String paymentId;
  final RefundJob job;
  final RefundClient client;
  final String reason;
  final String comments;
  final double amount;
  final String status;
  final List<String> attachments;
  final DateTime createdAt;

  GetRefundRequestsDetailResponseData({
    required this.id,
    required this.paymentId,
    required this.job,
    required this.client,
    required this.reason,
    required this.comments,
    required this.amount,
    required this.status,
    required this.attachments,
    required this.createdAt,
  });

  factory GetRefundRequestsDetailResponseData.fromJson(
    Map<String, dynamic> json,
  ) {
    return GetRefundRequestsDetailResponseData(
      id: json['id'],
      paymentId: json['paymentId'],
      job: RefundJob.fromJson(json['job']),
      client: RefundClient.fromJson(json['client']),
      reason: json['reason'],
      comments: json['comments'],
      amount: (json['amount'] as num).toDouble(),
      status: json['status'],
      attachments: List<String>.from(json['attachments']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class RefundJob {
  final String title;
  final String description;
  final String locationText;
  final String category;

  RefundJob({
    required this.title,
    required this.description,
    required this.locationText,
    required this.category,
  });

  factory RefundJob.fromJson(Map<String, dynamic> json) {
    return RefundJob(
      title: json['title'],
      description: json['description'],
      locationText: json['locationText'],
      category: json['category'],
    );
  }
}

class RefundClient {
  final String name;
  final String email;
  final String? avatarUrl;

  RefundClient({required this.name, required this.email, this.avatarUrl});

  factory RefundClient.fromJson(Map<String, dynamic> json) {
    return RefundClient(
      name: json['name'],
      email: json['email'],
      avatarUrl: json['avatarUrl'],
    );
  }
}
