import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/endpoints.dart';
import '../../../shared/models/failure.dart';
import '../bids/model/post_payment_checkout/post_payment_checkout_response.dart';

final checkoutRepoProvider = Provider<CheckoutRepo>((ref) => CheckoutRepo());

class CheckoutRepo {
  Future<Either<Failure, PostPaymentCheckoutResponse>> fetchUrl(
    String serviceId, {
    bool applyCashback = false,
    double? cashbackAmount,
    bool useMaxCashback = false,
  }) async {
    try {
      final url = AppEndpoints.checkout(serviceId);
      final body = <String, dynamic>{};
      if (applyCashback && cashbackAmount != null && cashbackAmount > 0) {
        num formatted = cashbackAmount;
        if (formatted == formatted.toInt()) {
          formatted = formatted.toInt();
        }
        body['applyCashback'] = formatted;
        body['useMaxCashback'] = useMaxCashback;
      }
      final response = await ApiClient.instance.post(url, data: body);

      final data = PostPaymentCheckoutResponse.fromJson(response.data);

      return Right(data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      String message = 'Failed to fetch checkout URL.';
      final data = e.response?.data;
      if (data is Map) {
        if (data['message'] != null) {
          if (data['message'] is List) {
            message = (data['message'] as List).join(', ');
          } else {
            message = data['message'].toString();
          }
        } else if (data['errors'] != null && data['errors'] is List && (data['errors'] as List).isNotEmpty) {
          message = (data['errors'] as List).join(', ');
        } else if (data['error'] != null) {
          message = data['error'].toString();
        }
      } else if (data is String && data.isNotEmpty) {
        message = data;
      } else if (e.message?.isNotEmpty == true) {
        message = e.message!;
      }

      return Left(Failure(message: message, statusCode: statusCode));
    } catch (e) {
      return Left(
        Failure(message: 'Error: $e', statusCode: 404),
      );
    }
  }
}
