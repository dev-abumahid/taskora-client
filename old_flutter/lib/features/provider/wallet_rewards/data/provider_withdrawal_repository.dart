import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/provider/wallet_rewards/model/provider_withdrawal_model.dart';

final providerWithdrawalRepositoryProvider =
    Provider<ProviderWithdrawalRepository>((ref) {
  return ProviderWithdrawalRepository();
});

final providerWithdrawalsProvider = FutureProvider.autoDispose
    .family<ProviderWithdrawalsData, int>((ref, page) async {
  final repo = ref.watch(providerWithdrawalRepositoryProvider);
  return repo.fetchWithdrawals(page: page, limit: 10);
});

class ProviderWithdrawalRepository {
  Future<ProviderWithdrawalsData> fetchWithdrawals({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final res = await ApiClient.instance.get(
        AppEndpoints.walletWithdrawals,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (res.data is Map<String, dynamic>) {
        final parsed = ProviderWithdrawalsResponse.fromJson(
          res.data as Map<String, dynamic>,
        );
        return parsed.data;
      }
      return const ProviderWithdrawalsData();
    } catch (_) {
      return const ProviderWithdrawalsData();
    }
  }

  Future<Map<String, dynamic>> requestWithdrawal({required num amount}) async {
    try {
      final res = await ApiClient.instance.post(
        AppEndpoints.walletWithdrawals,
        data: {
          'amount': amount,
        },
      );

      if (res.data is Map<String, dynamic>) {
        return res.data as Map<String, dynamic>;
      }
      return {'success': true, 'message': 'Withdrawal request submitted successfully'};
    } on DioException catch (e) {
      final data = e.response?.data;
      String message = 'Failed to submit withdrawal request.';
      if (data is Map && data['message'] != null) {
        if (data['message'] is List) {
          message = (data['message'] as List).join(', ');
        } else {
          message = data['message'].toString();
        }
      } else if (e.message != null && e.message!.isNotEmpty) {
        message = e.message!;
      }
      throw Exception(message);
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
