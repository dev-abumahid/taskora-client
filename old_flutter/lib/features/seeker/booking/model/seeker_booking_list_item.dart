import 'package:flutter/foundation.dart';

class SeekerBookingListItem {
  final String id;
  final String? clientName;
  final String? providerName;
  final String? categoryName;
  final String engagement; // 'single' | 'subscription'
  final int? durationMonths;
  final String status;
  final String? createdAt;

  SeekerBookingListItem({
    required this.id,
    this.clientName,
    this.providerName,
    this.categoryName,
    required this.engagement,
    this.durationMonths,
    required this.status,
    this.createdAt,
  });

  factory SeekerBookingListItem.fromJson(Map<String, dynamic> json) {
    // category can be a map {id, name}, a plain string, or null
    String? categoryName;
    final cat = json['category'];
    if (cat is Map<String, dynamic>) {
      categoryName = cat['name']?.toString() ?? cat['title']?.toString();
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

    return SeekerBookingListItem(
      id: json['id']?.toString() ?? '',
      clientName: json['clientName']?.toString(),
      providerName: json['providerName']?.toString(),
      categoryName: categoryName,
      engagement: json['engagement']?.toString() ?? 'single',
      durationMonths: durationMonths,
      status: json['status']?.toString() ?? 'posted',
      createdAt: json['createdAt']?.toString(),
    );
  }

  /// True when this booking is in a "processed" final-ish state.
  bool get isProcessed =>
      status == 'in_progress' ||
      status == 'completed' ||
      status == 'cancelled' ||
      status == 'rejected' ||
      status == 'processed';
}
