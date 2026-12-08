import 'package:flutter/foundation.dart';

class BookingDetail {
  final String id;
  final String? description;
  final String? categoryName;
  final String engagement;
  final int? durationMonths;
  final String? durationFrom;
  final String? durationDays; // e.g. "Fri, Sun, Tues"
  final String? locationText;
  final String status;
  final List<String> photoUrls;
  final String? clientName;
  final String? clientAvatarUrl;
  final String? clientId;
  final String? conversationId;
  final String? createdAt;

  BookingDetail({
    required this.id,
    this.description,
    this.categoryName,
    required this.engagement,
    this.durationMonths,
    this.durationFrom,
    this.durationDays,
    this.locationText,
    required this.status,
    required this.photoUrls,
    this.clientName,
    this.clientAvatarUrl,
    this.clientId,
    this.conversationId,
    this.createdAt,
  });

  factory BookingDetail.fromJson(Map<String, dynamic> json) {
    // category
    String? categoryName;
    final cat = json['category'];
    if (cat is String && cat.isNotEmpty) {
      categoryName = cat;
    } else if (cat is Map<String, dynamic>) {
      categoryName = cat['name']?.toString() ?? cat['title']?.toString();
    }

    // durationMonths – can be int or map
    int? durationMonths;
    String? durationFrom;
    String? durationDays;
    final dur = json['durationMonths'];
    if (dur is int) {
      durationMonths = dur;
    } else if (dur is Map<String, dynamic>) {
      durationMonths = dur['months'] as int?;
      durationFrom = dur['from']?.toString();
      durationDays = dur['days']?.toString();
    } else if (dur != null) {
      durationMonths = int.tryParse(dur.toString());
    }

    // locationText – can be string or map
    String? locationText;
    final loc = json['locationText'];
    if (loc is String) {
      locationText = loc;
    } else if (loc is Map<String, dynamic>) {
      locationText = loc['text']?.toString() ?? loc['display']?.toString();
    }

    // photos – list of maps or strings
    final List<String> photoUrls = [];
    final photos = json['photos'];
    if (photos is List) {
      for (final p in photos) {
        if (p is String && p.isNotEmpty) {
          photoUrls.add(p);
        } else if (p is Map<String, dynamic>) {
          final url =
              p['url']?.toString() ??
              p['fileUrl']?.toString() ??
              p['blobUrl']?.toString() ??
              p['photoUrl']?.toString() ??
              p['imageUrl']?.toString() ??
              p['path']?.toString() ??
              p['src']?.toString();
          if (url != null && url.isNotEmpty) photoUrls.add(url);
        }
      }
    }
    debugPrint('[BookingDetail] raw photos: ${json['photos']}');
    debugPrint('[BookingDetail] parsed photoUrls: $photoUrls');

    // clientAvatarUrl
    String? clientAvatarUrl;
    final avatar = json['clientAvatarUrl'];
    if (avatar is String) {
      clientAvatarUrl = avatar;
    } else if (avatar is Map<String, dynamic>) {
      clientAvatarUrl = avatar['url']?.toString();
    }

    // clientId
    String? clientId =
        json['clientId']?.toString() ??
        json['seekerId']?.toString() ??
        json['userId']?.toString();
    if (clientId == null && json['client'] is Map) {
      clientId =
          json['client']['id']?.toString() ?? json['client']['_id']?.toString();
    }

    return BookingDetail(
      id: json['id']?.toString() ?? '',
      description: json['description']?.toString(),
      categoryName: categoryName,
      engagement: json['engagement']?.toString() ?? 'single',
      durationMonths: durationMonths,
      durationFrom: durationFrom,
      durationDays: durationDays,
      locationText: locationText,
      status: json['status']?.toString() ?? 'posted',
      photoUrls: photoUrls,
      clientName: json['clientName']?.toString(),
      clientAvatarUrl: clientAvatarUrl,
      clientId: clientId,
      conversationId: json['conversationId']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }

  /// Human-readable duration for the detail modal.
  String get durationLabel {
    if (durationMonths == null) return "N/A";
    return durationMonths == 1 ? '1 Month' : '$durationMonths Months';
  }

  bool get isPending =>
      status == 'pending' ||
      status == 'posted' ||
      status == 'bidding' ||
      status == 'selected';
}
