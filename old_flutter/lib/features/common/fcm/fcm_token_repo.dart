import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/endpoints.dart';
import '../../../shared/models/failure.dart';

final fcmRepoProvider = Provider<FcmTokenRepo>((ref) => FcmTokenRepo());

class FcmTokenRepo {
  Future<Either<Failure, int>> register(String token, String platform) async {
    try {
      final url = AppEndpoints.notificationFcmToken;
      final body = {"token": token, "platform": platform};

      final response = await ApiClient.instance.post(url, data: body);
      final code = response.data['statusCode'] as int;

      return Right(code);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message =
          e.response?.data['message'] ?? 'Failed to register FCM token.';

      return Left(Failure(message: message, statusCode: statusCode));
    } catch (e) {
      return Left(
        Failure(message: 'Failed to register FCM token.', statusCode: 404),
      );
    }
  }

  Future<Either<Failure, int>> deleteFcm(String token) async {
    try {
      final url = AppEndpoints.removeFcm(token);
      final response = await ApiClient.instance.delete(url);

      final code = response.data['statusCode'] as int;

      return Right(code);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message =
          e.response?.data['message'] ?? 'Failed to delete FCM token.';

      return Left(Failure(message: message, statusCode: statusCode));
    } catch (e) {
      return Left(
        Failure(message: 'Failed to delete FCM token.', statusCode: 404),
      );
    }
  }
}
