import 'dart:convert';

import 'package:service_marketplace_au_frontend/features/provider/home/model/get_job_details/get_job_details_response_data.dart';

class GetJobDetailsResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetJobDetailsResponseData? data;
  final DateTime? timestamp;

  GetJobDetailsResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  GetJobDetailsResponse copyWith({
    bool? success,
    int? statusCode,
    String? message,
    GetJobDetailsResponseData? data,
    DateTime? timestamp,
  }) => GetJobDetailsResponse(
    success: success ?? this.success,
    statusCode: statusCode ?? this.statusCode,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory GetJobDetailsResponse.fromRawJson(String str) =>
      GetJobDetailsResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory GetJobDetailsResponse.fromJson(Map<String, dynamic> json) =>
      GetJobDetailsResponse(
        success: json["success"],
        statusCode: json["statusCode"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : GetJobDetailsResponseData.fromJson(json["data"]),
        timestamp: json["timestamp"] == null
            ? null
            : DateTime.parse(json["timestamp"]),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "statusCode": statusCode,
    "message": message,
    "data": data?.toJson(),
    "timestamp": timestamp?.toIso8601String(),
  };
}
