import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_employees/get_employees_response_data.dart';

class GetEmployeesResponse {
  final bool? success;
  final int? statusCode;
  final String? message;
  final List<GetEmployeeResponseData>? data;
  final String? timestamp;

  GetEmployeesResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory GetEmployeesResponse.fromJson(Map<String, dynamic> json) {
    List<GetEmployeeResponseData>? dataList;
    if (json['data'] is List) {
      dataList = (json['data'] as List)
          .map(
            (e) => GetEmployeeResponseData.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    }
    return GetEmployeesResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: dataList,
      timestamp: json['timestamp'],
    );
  }
}
