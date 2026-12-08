import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/admin/payments/model/get_payment_summary/get_payment_summary_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/payments/model/get_payments_list/get_payments_list_request.dart';
import 'package:service_marketplace_au_frontend/features/admin/payments/model/get_payments_list/get_payments_list_response.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => PaymentRepository(),
);

class PaymentRepository {
  /// Fetch payment summary for admin
  Future<GetPaymentSummaryResponse> fetchPaymentSummary() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminPaymentSummary,
      );

      debugPrint('Fetch Payment Summary Success: ${response.data}');

      return GetPaymentSummaryResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchPaymentSummary): $e');
      rethrow;
    }
  }

  /// Fetch list of payments with filters and pagination
  Future<GetPaymentsListResponse> fetchPaymentsList(
    GetPaymentsListRequest filters,
  ) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminPayments,
        queryParameters: filters.toJson(),
      );

      debugPrint('Fetch Payments List Success: ${response.data}');

      return GetPaymentsListResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (fetchPaymentsList): $e');
      rethrow;
    }
  }
}
