import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/model/provider_payment_list_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/model/provider_payment_list_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/model/provider_payment_summary.dart';

final providerPaymentRepositoryProvider = Provider<ProviderPaymentRepository>(
  (ref) => ProviderPaymentRepository(),
);

class ProviderPaymentRepository {
  Future<ProviderPaymentSummary> getSummary() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerPaymentSummary,
      );
      debugPrint('Provider Payment Summary: ${response.data}');
      final body = response.data as Map<String, dynamic>;
      // Unwrap if API wraps in a `data` key
      final payload = body.containsKey('data')
          ? body['data'] as Map<String, dynamic>
          : body;
      return ProviderPaymentSummary.fromJson(payload);
    } catch (e) {
      debugPrint('ProviderPaymentRepository.getSummary error: $e');
      rethrow;
    }
  }

  Future<ProviderPaymentListResponse> getList({
    required ProviderPaymentListRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.providerPaymentList,
        queryParameters: request.toQueryParams(),
      );
      debugPrint('Provider Payment List: ${response.data}');
      final body = response.data as Map<String, dynamic>;
      // Unwrap if API wraps in a `data` key
      final payload = body.containsKey('data') && body['data'] is Map
          ? body['data'] as Map<String, dynamic>
          : body;
      return ProviderPaymentListResponse.fromJson(payload);
    } catch (e) {
      debugPrint('ProviderPaymentRepository.getList error: $e');
      rethrow;
    }
  }
}
