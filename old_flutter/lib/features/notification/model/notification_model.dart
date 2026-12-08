class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic> data;
  final DateTime? readAt;
  final DateTime? sentAt;
  final String createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.data,
    this.readAt,
    this.sentAt,
    required this.createdAt,
  });

  bool get isRead => readAt != null;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    // readAt / sentAt may be null, a date string, or an empty object {}
    DateTime? parseDate(dynamic val) {
      if (val == null || val is Map) return null;
      return DateTime.tryParse(val.toString());
    }

    return NotificationModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      type: json['type'] as String? ?? '',
      data: json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : {},
      readAt: parseDate(json['readAt']),
      sentAt: parseDate(json['sentAt']),
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}
