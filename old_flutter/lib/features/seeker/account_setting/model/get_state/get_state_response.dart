import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_response_data.dart';

class GetStateResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetStateResponseList? data;
  final String? timestamp;

  GetStateResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetStateResponse.fromJson(Map<String, dynamic> json) {
    return GetStateResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetStateResponseList.fromJson(json['data'] as Map<String, dynamic>)
          : null,
      timestamp: json['timestamp'],
    );
  }
}

class GetStateResponseList {
  final List<GetStateResponseData> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  GetStateResponseList({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetStateResponseList.fromJson(Map<String, dynamic> json) {
    return GetStateResponseList(
      items:
          (json['items'] as List?)
              ?.map(
                (x) => GetStateResponseData.fromJson(x as Map<String, dynamic>),
              )
              .toList() ??
          [],
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
      totalPages: json['totalPages'] as int? ?? 1,
    );
  }
}
