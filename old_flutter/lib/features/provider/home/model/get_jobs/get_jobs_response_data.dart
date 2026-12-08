import 'dart:convert';

class GetJobsResponseData {
  final List<Item>? items;
  final int? total;
  final int? page;
  final int? limit;
  final int? totalPages;

  GetJobsResponseData({
    this.items,
    this.total,
    this.page,
    this.limit,
    this.totalPages,
  });

  GetJobsResponseData copyWith({
    List<Item>? items,
    int? total,
    int? page,
    int? limit,
    int? totalPages,
  }) => GetJobsResponseData(
    items: items ?? this.items,
    total: total ?? this.total,
    page: page ?? this.page,
    limit: limit ?? this.limit,
    totalPages: totalPages ?? this.totalPages,
  );

  factory GetJobsResponseData.fromRawJson(String str) =>
      GetJobsResponseData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory GetJobsResponseData.fromJson(Map<String, dynamic> json) =>
      GetJobsResponseData(
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
    "items": items == null
        ? []
        : List<dynamic>.from(items!.map((x) => x.toJson())),
    "total": total,
    "page": page,
    "limit": limit,
    "totalPages": totalPages,
  };
}

class Item {
  final String? id;
  final String? jobRef;
  final String? title;
  final String? description;
  final int? budgetPrice;
  final String? locationText;
  final Category? category;
  final DateTime? createdAt;

  Item({
    this.id,
    this.jobRef,
    this.title,
    this.description,
    this.budgetPrice,
    this.locationText,
    this.category,
    this.createdAt,
  });

  Item copyWith({
    String? id,
    String? jobRef,
    String? title,
    String? description,
    int? budgetPrice,
    String? locationText,
    Category? category,
    DateTime? createdAt,
  }) => Item(
    id: id ?? this.id,
    jobRef: jobRef ?? this.jobRef,
    title: title ?? this.title,
    description: description ?? this.description,
    budgetPrice: budgetPrice ?? this.budgetPrice,
    locationText: locationText ?? this.locationText,
    category: category ?? this.category,
    createdAt: createdAt ?? this.createdAt,
  );

  factory Item.fromRawJson(String str) => Item.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Item.fromJson(Map<String, dynamic> json) => Item(
    id: json["id"],
    jobRef: json["jobRef"],
    title: json["title"],
    description: json["description"],
    budgetPrice: json["budgetPrice"],
    locationText: json["locationText"],
    category: json["category"] == null
        ? null
        : Category.fromJson(json["category"]),
    createdAt: json["createdAt"] == null
        ? null
        : DateTime.parse(json["createdAt"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "jobRef": jobRef,
    "title": title,
    "description": description,
    "budgetPrice": budgetPrice,
    "locationText": locationText,
    "category": category?.toJson(),
    "createdAt": createdAt?.toIso8601String(),
  };
}

class Category {
  final String? id;
  final String? name;

  Category({this.id, this.name});

  Category copyWith({String? id, String? name}) =>
      Category(id: id ?? this.id, name: name ?? this.name);

  factory Category.fromRawJson(String str) =>
      Category.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Category.fromJson(Map<String, dynamic> json) =>
      Category(id: json["id"], name: json["name"]);

  Map<String, dynamic> toJson() => {"id": id, "name": name};
}
