import 'dart:convert';

import 'package:service_marketplace_au_frontend/features/provider/home/model/get_jobs/get_jobs_response_data.dart';

class GetJobsResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetJobsResponseData? data;
  final DateTime? timestamp;

  GetJobsResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  GetJobsResponse copyWith({
    bool? success,
    int? statusCode,
    String? message,
    GetJobsResponseData? data,
    DateTime? timestamp,
  }) => GetJobsResponse(
    success: success ?? this.success,
    statusCode: statusCode ?? this.statusCode,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory GetJobsResponse.fromRawJson(String str) =>
      GetJobsResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory GetJobsResponse.fromJson(Map<String, dynamic> json) =>
      GetJobsResponse(
        success: json["success"],
        statusCode: json["statusCode"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : GetJobsResponseData.fromJson(json["data"]),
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
