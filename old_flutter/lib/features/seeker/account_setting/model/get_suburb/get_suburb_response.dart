import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_response_data.dart';

class GetSuburbResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final GetSuburbResponseList? data;
  final String? timestamp;

  GetSuburbResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetSuburbResponse.fromJson(Map<String, dynamic> json) {
    return GetSuburbResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? GetSuburbResponseList.fromJson(json['data'] as Map<String, dynamic>)
          : null,
      timestamp: json['timestamp'],
    );
  }
}

class GetSuburbResponseList {
  final List<GetSuburbResponseData> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  GetSuburbResponseList({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetSuburbResponseList.fromJson(Map<String, dynamic> json) {
    return GetSuburbResponseList(
      items:
          (json['items'] as List?)
              ?.map(
                (x) =>
                    GetSuburbResponseData.fromJson(x as Map<String, dynamic>),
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
