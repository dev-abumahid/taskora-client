import 'dart:convert';

class GetJobContractResponse {
  final bool success;
  final int statusCode;
  final String message;
  final JobContractData? data;
  final String? timestamp;

  const GetJobContractResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
    this.timestamp,
  });

  static Map<String, dynamic> _toMap(dynamic raw) {
    if (raw == null) return {};
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return decoded.map((key, value) => MapEntry(key.toString(), value));
        }
      } catch (_) {}
    }
    return {};
  }

  factory GetJobContractResponse.fromJson(dynamic rawJson) {
    final json = _toMap(rawJson);
    final rawData = json['data'];
    final dataMap = rawData != null ? _toMap(rawData) : null;

    return GetJobContractResponse(
      success: json['success'] as bool? ?? (json['statusCode'] == 200),
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 200,
      message: json['message']?.toString() ?? '',
      data: dataMap != null && dataMap.isNotEmpty
          ? JobContractData.fromJson(dataMap)
          : null,
      timestamp: json['timestamp']?.toString(),
    );
  }
}

class JobContractData {
  final String id;
  final String jobId;
  final double depositAmount;
  final String paymentFrequency;
  final bool earlyTermination;
  final bool confidentialityClause;
  final String? additionalClause;
  final String? createdAt;

  const JobContractData({
    required this.id,
    required this.jobId,
    required this.depositAmount,
    required this.paymentFrequency,
    required this.earlyTermination,
    required this.confidentialityClause,
    this.additionalClause,
    this.createdAt,
  });

  static Map<String, dynamic> _toMap(dynamic raw) {
    if (raw == null) return {};
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return decoded.map((key, value) => MapEntry(key.toString(), value));
        }
      } catch (_) {}
    }
    return {};
  }

  factory JobContractData.fromJson(dynamic rawJson) {
    final json = _toMap(rawJson);
    return JobContractData(
      id: json['id']?.toString() ?? '',
      jobId: json['jobId']?.toString() ?? '',
      depositAmount: (json['depositAmount'] as num?)?.toDouble() ?? 0.0,
      paymentFrequency: json['paymentFrequency']?.toString() ?? '',
      earlyTermination: json['earlyTermination'] as bool? ?? false,
      confidentialityClause: json['confidentialityClause'] as bool? ?? false,
      additionalClause: json['additionalClause']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }
}
