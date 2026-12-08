class FeedItem {
  final String id;
  final String jobRef;
  final String title;
  final dynamic description;
  final dynamic budgetPrice;
  final String currency;
  final String? serviceDuration;
  final dynamic locationText;
  final Map<String, dynamic>? category;
  final String createdAt;

  const FeedItem({
    required this.id,
    required this.jobRef,
    required this.title,
    required this.description,
    required this.budgetPrice,
    required this.currency,
    required this.locationText,
    this.serviceDuration,
    this.category,
    required this.createdAt,
  });

  factory FeedItem.fromJson(Map<String, dynamic> json) {
    return FeedItem(
      id: json['id'] as String? ?? '',
      jobRef: json['jobRef'] as String? ?? '',
      title: json['title'] as String? ?? '',
      serviceDuration: json['serviceDuration'] as String?,
      description: json['description'],
      budgetPrice: (json['budgetPrice'] as num).toDouble(),
      currency: json['currency'] ?? "AUD",
      locationText: json['locationText'],
      category: json['category'] as Map<String, dynamic>?,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  String get categoryName => category?['name'] as String? ?? '';

  int get budgetPriceInt {
    if (budgetPrice is int) return budgetPrice as int;
    if (budgetPrice is double) return (budgetPrice as double).toInt();
    if (budgetPrice is String) return int.tryParse(budgetPrice as String) ?? 0;
    return 0;
  }

  String get locationString {
    if (locationText is String) return locationText as String;
    return '';
  }

  String get descriptionString {
    if (description is String) return description as String;
    return '';
  }
}
