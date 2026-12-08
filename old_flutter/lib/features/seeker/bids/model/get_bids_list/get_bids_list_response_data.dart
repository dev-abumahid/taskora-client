import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetBidsListResponseData {
  final List<BidsItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetBidsListResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetBidsListResponseData.fromJson(Map<String, dynamic> json) {
    return GetBidsListResponseData(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => BidsItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }
}

class BidsItem {
  final String id;
  final String createdAt;
  final double offerPrice;
  final String currency;
  final String status;
  final BidProvider provider;
  final BidJob job;
  final String? conversationId;
  final int unreadMessageCount;

  const BidsItem({
    required this.id,
    required this.createdAt,
    required this.offerPrice,
    required this.currency,
    required this.status,
    required this.provider,
    required this.job,
    this.conversationId,
    this.unreadMessageCount = 0,
  });

  factory BidsItem.fromJson(Map<String, dynamic> json) {
    return BidsItem(
      id: json['id'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      offerPrice: (json['offerPrice'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'AUD',
      status: json['status'] as String? ?? 'submitted',
      provider: BidProvider.fromJson(json['provider'] as Map<String, dynamic>),
      job: BidJob.fromJson(json['job'] as Map<String, dynamic>),
      conversationId: json['conversationId'] as String?,
      unreadMessageCount: json['unreadMessageCount'] as int? ?? 0,
    );
  }
}

class BidProvider {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final double avgRating;

  const BidProvider({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.avatarUrl,
    required this.avgRating,
  });

  factory BidProvider.fromJson(Map<String, dynamic> json) {
    return BidProvider(
      id: json['id'] as String? ?? '',
      name: (json['name'] is Map)
          ? (json['name']['firstName'] ?? '')
          : (json['name'] as String? ?? ''),
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class BidJob {
  final String id;
  final String title;
  final String description;
  final String location;
  final String serviceDuration;
  final bool isLongTerm;
  final String category;

  const BidJob({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.serviceDuration,
    required this.isLongTerm,
    required this.category,
  });

  factory BidJob.fromJson(Map<String, dynamic> json) {
    return BidJob(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      location: json['location'] as String? ?? '',
      serviceDuration: json['serviceDuration'] as String? ?? '',
      isLongTerm: json['isLongTerm'] as bool? ?? false,
      category: json['category'] as String? ?? '',
    );
  }
}
