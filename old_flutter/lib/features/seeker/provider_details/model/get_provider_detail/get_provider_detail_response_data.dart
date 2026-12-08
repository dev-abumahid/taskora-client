// Extracts a plain string from a value that may be String, Map, or null.
String _flexString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  if (value is String) return value.isNotEmpty ? value : fallback;
  if (value is Map) {
    final found =
        value['en'] ??
        value['name'] ??
        value['value'] ??
        value['number'] ??
        value['url'];
    if (found != null) return found.toString();
    final first = value.values
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .firstOrNull;
    return first ?? fallback;
  }
  return value.toString();
}

// Extracts a double from a value that may be num, String, Map, or null.
double? _flexDouble(dynamic value) {
  if (value == null) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  if (value is Map) {
    final inner = value['value'] ?? value.values.firstOrNull;
    return _flexDouble(inner);
  }
  return 0.0;
}

class GetProviderDetailResponseData {
  final String id;
  final dynamic _businessName;
  final dynamic _avatarUrl;
  final List<String> categories;
  final List<String> skills;
  final dynamic _country;
  final bool isVerified;
  final bool isCertified;
  final String email;
  final dynamic _phone;
  final dynamic _bio;
  final double? ratePerHourWeekday;
  final double? ratePerHourWeekend;
  final double? ratePerHourHoliday;
  final double? subscriptionRate1Month;
  final double? subscriptionRate3Months;
  final double? subscriptionRate6Months;
  final double? avgRating;
  final int jobsDone;
  final int rehired;
  final dynamic _jobSuccessRate;
  final dynamic _recommendationRate;
  final dynamic _onTimeRate;
  final dynamic _onBudgetRate;
  final List<ProviderEmployee> employees;
  final bool isFavourite;

  // Convenience string getters
  String get name => _flexString(_businessName, fallback: 'Unknown Provider');
  String get avatarUrlString => _flexString(_avatarUrl);
  String get countryString => _flexString(_country, fallback: 'Australia');
  String get phoneString => _flexString(_phone);
  String get description => _flexString(_bio);

  // Convenience rate getters (0–100)
  double? get jobSuccessRateValue => _flexDouble(_jobSuccessRate);
  double? get recommendationRateValue => _flexDouble(_recommendationRate);
  double? get onTimeRateValue => _flexDouble(_onTimeRate);
  double? get onBudgetRateValue => _flexDouble(_onBudgetRate);

  const GetProviderDetailResponseData({
    required this.id,
    required dynamic businessName,
    required dynamic avatarUrl,
    required this.categories,
    required this.skills,
    required dynamic country,
    required this.isVerified,
    required this.isCertified,
    required this.email,
    required dynamic phone,
    required dynamic bio,
    required this.ratePerHourWeekday,
    required this.ratePerHourWeekend,
    required this.ratePerHourHoliday,
    required this.subscriptionRate1Month,
    required this.subscriptionRate3Months,
    required this.subscriptionRate6Months,
    required this.avgRating,
    required this.jobsDone,
    required this.rehired,
    required dynamic jobSuccessRate,
    required dynamic recommendationRate,
    required dynamic onTimeRate,
    required dynamic onBudgetRate,
    required this.employees,
    required this.isFavourite,
  }) : _businessName = businessName,
       _avatarUrl = avatarUrl,
       _country = country,
       _phone = phone,
       _bio = bio,
       _jobSuccessRate = jobSuccessRate,
       _recommendationRate = recommendationRate,
       _onTimeRate = onTimeRate,
       _onBudgetRate = onBudgetRate;

  factory GetProviderDetailResponseData.fromJson(Map<String, dynamic> json) {
    return GetProviderDetailResponseData(
      id: json['id']?.toString() ?? '',
      businessName: json['businessName'],
      avatarUrl: json['avatarUrl'],
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      skills:
          (json['skills'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      country: json['country'],
      isVerified: json['isVerified'] as bool? ?? false,
      isCertified: json['isCertified'] as bool? ?? false,
      email: json['email']?.toString() ?? '',
      phone: json['phone'],
      bio: json['bio'],
      ratePerHourWeekday: _flexDouble(json['ratePerHourWeekday']),
      ratePerHourWeekend: _flexDouble(json['ratePerHourWeekend']),
      ratePerHourHoliday: _flexDouble(json['ratePerHourHoliday']),
      subscriptionRate1Month: _flexDouble(json['subscriptionRate1Month']),
      subscriptionRate3Months: _flexDouble(json['subscriptionRate3Months']),
      subscriptionRate6Months: _flexDouble(json['subscriptionRate6Months']),
      avgRating: _flexDouble(json['avgRating']),
      jobsDone: (json['jobsDone'] as num?)?.toInt() ?? 0,
      rehired: (json['rehired'] as num?)?.toInt() ?? 0,
      jobSuccessRate: json['jobSuccessRate'],
      recommendationRate: json['recommendationRate'],
      onTimeRate: json['onTimeRate'],
      onBudgetRate: json['onBudgetRate'],
      employees:
          (json['employees'] as List<dynamic>?)
              ?.map((e) => ProviderEmployee.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      isFavourite: json['isFavourite'] as bool? ?? false,
    );
  }
}

class ProviderEmployee {
  final String id;
  final String name;
  final String designation;
  final bool isOwner;
  final String avatarUrl;

  const ProviderEmployee({
    required this.id,
    required this.name,
    required this.designation,
    required this.isOwner,
    required this.avatarUrl,
  });

  factory ProviderEmployee.fromJson(Map<String, dynamic> json) {
    return ProviderEmployee(
      id: json['id']?.toString() ?? '',
      name: _parseName(json['name']),
      designation: json['designation']?.toString() ?? '',
      isOwner: json['isOwner'] as bool? ?? false,
      avatarUrl: _flexString(json['avatarUrl']),
    );
  }

  static String _parseName(dynamic name) {
    if (name is Map) {
      final full =
          '${name['firstName'] ?? name['first'] ?? ''} ${name['lastName'] ?? name['last'] ?? ''}'
              .trim();
      return full.isNotEmpty ? full : _flexString(name);
    }
    return name?.toString() ?? '';
  }
}
