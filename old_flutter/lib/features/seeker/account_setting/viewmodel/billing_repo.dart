import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../shared/models/failure.dart';
import '../model/billing_customer/billing_customer_response.dart';

final billingRepoProvider = Provider<BillingRepo>((ref) => BillingRepo());

class BillingRepo {
  Future<Either<Failure, BillingCustomerResponse>> fetchBillingStatus() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.billingCustomer,
      );

      final data = BillingCustomerResponse.fromJson(response.data);

      return Right(data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message =
          e.response?.data['message'] ?? 'Failed to fetch billing customer.';

      return Left(Failure(message: message, statusCode: statusCode));
    } catch (e) {
      return Left(
        Failure(message: 'Failed to fetch billing customer.', statusCode: 404),
      );
    }
  }

  Future<Either<Failure, BillingCustomerResponse>>
  createBillingCustomer() async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.billingCustomer,
      );

      final data = BillingCustomerResponse.fromJson(response.data);

      return Right(data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message =
          e.response?.data['message'] ?? 'Failed to create billing customer.';

      return Left(Failure(message: message, statusCode: statusCode));
    } catch (e) {
      return Left(
        Failure(message: 'Failed to create billing customer.', statusCode: 404),
      );
    }
  }
}
