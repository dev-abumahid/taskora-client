class SeekerBookingDetail {
  final String id;
  final String? description;
  final String? categoryName;
  final String engagement;
  final int? durationMonths;
  final String? durationFrom;
  final String? durationDays;
  final String? locationText;
  final String status;
  final String? providerid;
  final List<String> photoUrls;
  final String? clientName;
  final String? providerName;
  final String? providerAvatarUrl;
  final String? conversationId;
  final String? createdAt;

  SeekerBookingDetail({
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
    this.providerName,
    this.providerid,
    this.providerAvatarUrl,
    this.conversationId,
    this.createdAt,
  });

  factory SeekerBookingDetail.fromJson(Map<String, dynamic> json) {
    String? categoryName;
    final cat = json['category'];
    if (cat is String && cat.isNotEmpty) {
      categoryName = cat;
    } else if (cat is Map<String, dynamic>) {
      categoryName = cat['name']?.toString() ?? cat['title']?.toString();
    }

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

    String? locationText;
    final loc = json['locationText'] ?? json['location'];
    if (loc is String && loc.isNotEmpty) {
      locationText = loc;
    } else if (loc is Map<String, dynamic>) {
      locationText = loc['text']?.toString() ?? loc['address']?.toString();
    }

    List<String> photoUrls = [];
    if (json['photos'] is List) {
      for (final p in json['photos']) {
        if (p is String) {
          photoUrls.add(p);
        } else if (p is Map<String, dynamic>) {
          final url =
              p['url']?.toString() ??
              p['photoUrl']?.toString() ??
              p['imageUrl']?.toString() ??
              p['path']?.toString() ??
              p['src']?.toString();
          if (url != null && url.isNotEmpty) photoUrls.add(url);
        }
      }
    }

    String? providerAvatarUrl;
    final avatar = json['providerAvatarUrl'];
    if (avatar is String) {
      providerAvatarUrl = avatar;
    } else if (avatar is Map<String, dynamic>) {
      providerAvatarUrl = avatar['url']?.toString();
    }

    return SeekerBookingDetail(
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
      providerName: json['providerName']?.toString(),
      providerid: json['providerId']?.toString(),
      providerAvatarUrl: providerAvatarUrl,
      conversationId: json['conversationId']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }

  String get durationLabel {
    if (engagement == 'single') return 'Single Task';
    if (durationMonths == null) return 'Subscription';
    return durationMonths == 1 ? '1 Month' : '$durationMonths Months';
  }

  bool get isPending =>
      status == 'pending' ||
      status == 'posted' ||
      status == 'bidding' ||
      status == 'selected';
}
