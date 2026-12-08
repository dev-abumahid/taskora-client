import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class SkillItem {
  final String label;
  final String value;
  final String? categoryId;

  SkillItem({required this.label, required this.value, this.categoryId});

  String get id => value;
  String get name => label;

  factory SkillItem.fromJson(Map<String, dynamic> json) => SkillItem(
    label: (json['name'] ?? json['label'] ?? '').toString(),
    value: (json['id'] ?? json['value'] ?? '').toString(),
    categoryId: json['categoryId']?.toString(),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillItem &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;
}

class SkillsResponse {
  final List<SkillItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  SkillsResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory SkillsResponse.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] as List? ?? [];
    return SkillsResponse(
      items: itemsList
          .map((e) => SkillItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}
