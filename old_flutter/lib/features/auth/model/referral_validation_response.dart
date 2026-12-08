class ReferralValidationResponse {
  final bool success;
  final int statusCode;
  final String message;
  final ReferralValidationData? data;

  const ReferralValidationResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
  });

  bool get isValid => data?.valid == true;
  String? get program => data?.program;
  String? get referrerFirstName => data?.referrerFirstName;

  factory ReferralValidationResponse.fromJson(Map<String, dynamic> json) {
    return ReferralValidationResponse(
      success: json['success'] as bool? ?? false,
      statusCode: json['statusCode'] as int? ?? 200,
      message: json['message'] as String? ?? '',
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? ReferralValidationData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  factory ReferralValidationResponse.invalid({String message = 'Invalid referral code'}) {
    return ReferralValidationResponse(
      success: false,
      statusCode: 400,
      message: message,
      data: const ReferralValidationData(valid: false),
    );
  }
}

class ReferralValidationData {
  final bool valid;
  final String? program; // 'provider' or 'seeker'
  final String? referrerFirstName;

  const ReferralValidationData({
    required this.valid,
    this.program,
    this.referrerFirstName,
  });

  factory ReferralValidationData.fromJson(Map<String, dynamic> json) {
    return ReferralValidationData(
      valid: json['valid'] as bool? ?? false,
      program: json['program'] as String?,
      referrerFirstName:
          (json['referrerFirstName'] ?? json['referrerName']) as String?,
    );
  }
}
