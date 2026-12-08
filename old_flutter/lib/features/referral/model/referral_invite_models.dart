import 'package:service_marketplace_au_frontend/features/referral/model/referral_summary_models.dart';

class ReferralInviteData {
  final bool sent;
  final String recipientEmail;
  final String referralCode;
  final String referralLink;

  const ReferralInviteData({
    this.sent = false,
    this.recipientEmail = '',
    this.referralCode = '',
    this.referralLink = '',
  });

  factory ReferralInviteData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ReferralInviteData();
    final rawLink = (json['referralLink'] as String?) ?? '';
    return ReferralInviteData(
      sent: json['sent'] == true,
      recipientEmail: (json['recipientEmail'] as String?) ?? '',
      referralCode: (json['referralCode'] as String?) ?? '',
      referralLink: formatReferralLinkWithHash(rawLink),
    );
  }
}

class ReferralInviteResponse {
  final bool success;
  final int statusCode;
  final String message;
  final ReferralInviteData? data;
  final String? timestamp;

  const ReferralInviteResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
    this.timestamp,
  });

  factory ReferralInviteResponse.fromJson(Map<String, dynamic> json) {
    final rawMessage = json['message'];
    final parsedMessage = _parseMessage(rawMessage) ?? '';
    final rawData = json['data'];
    return ReferralInviteResponse(
      success: json['success'] == true,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 200,
      message: parsedMessage,
      data: rawData is Map
          ? ReferralInviteData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
      timestamp: json['timestamp'] as String?,
    );
  }

  static String? _parseMessage(dynamic raw) {
    if (raw is List) {
      final parts = raw
          .map((e) => e?.toString().trim() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
      if (parts.isNotEmpty) return parts.join(', ');
    } else if (raw != null) {
      final text = raw.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }
}
