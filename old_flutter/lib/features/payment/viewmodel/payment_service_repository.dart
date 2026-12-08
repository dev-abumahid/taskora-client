import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_services/get_payment_services_request.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_services/get_payment_services_response.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_services/get_payment_services_response_data.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_status_count/get_payment_status_count_request.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_status_count/get_payment_status_count_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_job_contract/get_job_contract_response.dart';

final paymentServiceRepositoryProvider = Provider<PaymentServiceRepository>(
  (ref) => PaymentServiceRepository(),
);

class PaymentServiceRepository {
  Future<GetPaymentServicesResponse> getPaymentServices({
    required GetPaymentServicesRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.myPaymentServices,
        queryParameters: request.toQueryParamsJson(),
      );
      debugPrint('Get Payment Services Success: ${response.data}');
      final servicesResponse = GetPaymentServicesResponse.fromJson(
        response.data as Map<String, dynamic>,
      );

      // Simultaneously fetch contracts for long term items with contract
      final contractFutures = servicesResponse.data.items.map((item) async {
        if (item.isLongTerm && item.hasContract) {
          try {
            final contractRes = await ApiClient.instance.get(
              AppEndpoints.acceptJobContract.replaceAll('{id}', item.id),
            );
            final contractData = GetJobContractResponse.fromJson(
              contractRes.data,
            ).data;
            if (contractData != null && contractData.depositAmount > 0) {
              debugPrint(
                'Simultaneously fetched contract for ${item.id}: depositAmount=${contractData.depositAmount}',
              );
              return item.copyWith(
                contractDeposit: contractData.depositAmount,
                contractData: contractData,
              );
            }
          } catch (e) {
            debugPrint(
              'Failed to simultaneously fetch contract for ${item.id}: $e',
            );
          }
        }
        return item;
      }).toList();

      final enrichedItems = await Future.wait(contractFutures);

      return GetPaymentServicesResponse(
        success: servicesResponse.success,
        statusCode: servicesResponse.statusCode,
        message: servicesResponse.message,
        data: GetPaymentServicesResponseData(
          items: enrichedItems,
          total: servicesResponse.data.total,
          page: servicesResponse.data.page,
          limit: servicesResponse.data.limit,
          totalPages: servicesResponse.data.totalPages,
        ),
        timestamp: servicesResponse.timestamp,
      );
    } catch (e) {
      debugPrint('Repository Error (getPaymentServices): $e');
      rethrow;
    }
  }

  Future<GetPaymentStatusCountResponse> getPaymentStatusCount({
    required GetPaymentStatusCountRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.myPaymentServicesCount,
      );
      debugPrint('Get Payment Status Count Success: ${response.data}');
      return GetPaymentStatusCountResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getPaymentStatusCount): $e');
      rethrow;
    }
  }
}
