class BookingListItem {
  final String id;
  final String? jobId;
  final String? clientName;
  final String? categoryName;
  final String engagement; // 'single' | 'subscription'
  final int? durationMonths;
  final String status;
  final String? createdAt;

  BookingListItem({
    required this.id,
    this.jobId,
    this.clientName,
    this.categoryName,
    required this.engagement,
    this.durationMonths,
    required this.status,
    this.createdAt,
  });

  factory BookingListItem.fromJson(Map<String, dynamic> json) {
    // category can be a map {id, name}, a plain string, or null
    String? categoryName;
    final cat = json['category'];
    if (cat is Map<String, dynamic>) {
      categoryName = cat['name']?.toString();
    } else if (cat is String && cat.isNotEmpty) {
      categoryName = cat;
    }

    // durationMonths can be a number or an object
    int? durationMonths;
    final dur = json['durationMonths'];
    if (dur is int) {
      durationMonths = dur;
    } else if (dur is Map<String, dynamic>) {
      durationMonths = dur['months'] as int?;
    } else if (dur != null) {
      durationMonths = int.tryParse(dur.toString());
    }

    return BookingListItem(
      id: json['id']?.toString() ?? '',
      jobId: json['jobId']?.toString(),
      clientName: json['clientName']?.toString(),
      categoryName: categoryName,
      engagement: json['engagement']?.toString() ?? 'single',
      durationMonths: durationMonths,
      status: json['status']?.toString() ?? 'posted',
      createdAt: json['createdAt']?.toString(),
    );
  }

  /// Human-readable duration for the Duration column.
  String get durationLabel {
    if (durationMonths == null) return "N/A";
    return durationMonths == 1 ? '1 Month' : '$durationMonths Months';
  }

  /// True when this booking is in a "processed" final-ish state.
  bool get isProcessed =>
      status == 'in_progress' ||
      status == 'completed' ||
      status == 'cancelled' ||
      status == 'rejected';
}
