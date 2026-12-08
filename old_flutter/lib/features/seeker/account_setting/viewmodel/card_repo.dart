import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../shared/models/failure.dart';
import '../model/delete_card/delete_card_response.dart';
import '../model/get_cards/get_cards_response.dart';

final cardRepoProvider = Provider<CardRepo>((ref) => CardRepo());

class CardRepo {
  Future<Either<Failure, GetCardsResponse>> fetchCards() async {
    try {
      final response = await ApiClient.instance.get(AppEndpoints.seekerMyCards);

      final data = GetCardsResponse.fromJson(response.data);

      return Right(data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message = e.response?.data['message'] ?? 'Failed to fetch cards.';

      return Left(Failure(message: message, statusCode: statusCode));
    } catch (e) {
      return Left(Failure(message: 'Failed to fetch cards.', statusCode: 404));
    }
  }

  Future<Either<Failure, DeleteCardResponse>> delete(String id) async {
    try {
      final response = await ApiClient.instance.delete(
        '${AppEndpoints.seekerMyCards}/$id',
      );

      final data = DeleteCardResponse.fromJson(response.data);

      return Right(data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message = e.response?.data['message'] ?? 'Failed to delete card.';

      return Left(Failure(message: message, statusCode: statusCode));
    } catch (e) {
      return Left(Failure(message: 'Failed to delete card.', statusCode: 404));
    }
  }
}
