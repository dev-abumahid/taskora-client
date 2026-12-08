import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/referral_summary_models.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/referred_users_response.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/wallet_rewards_models.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/wallet_transactions_models.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/cashback_quote_model.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/referral_invite_models.dart';

final referralRepositoryProvider = Provider<ReferralRepository>((ref) {
  return ReferralRepository();
});

final publicReferralProgramsProvider =
    FutureProvider.autoDispose<PublicReferralProgramsData>((ref) async {
  final repo = ref.watch(referralRepositoryProvider);
  return repo.fetchPublicReferralPrograms();
});

final referralSummaryProvider =
    FutureProvider.autoDispose<ReferralSummaryData>((ref) async {
  final repo = ref.watch(referralRepositoryProvider);
  return repo.fetchReferralSummary();
});

final referralProgressProvider =
    FutureProvider.autoDispose<ReferralProgressData>((ref) async {
  final repo = ref.watch(referralRepositoryProvider);
  return repo.fetchReferralProgress();
});

final walletSummaryProvider =
    FutureProvider.autoDispose<WalletSummaryData>((ref) async {
  final repo = ref.watch(referralRepositoryProvider);
  return repo.fetchWalletSummary();
});

final cashbackQuoteProvider =
    FutureProvider.autoDispose.family<CashbackQuoteData?, String>((ref, jobId) async {
  if (jobId.isEmpty) return null;
  final repo = ref.watch(referralRepositoryProvider);
  return repo.fetchCashbackQuote(jobId);
});

class ReferralRepository {
  Future<PublicReferralProgramsData> fetchPublicReferralPrograms() async {
    try {
      final res = await ApiClient.instance.get(AppEndpoints.publicReferralPrograms);
      if (res.data is Map<String, dynamic>) {
        final parsed = PublicReferralProgramsResponse.fromJson(
          res.data as Map<String, dynamic>,
        );
        return parsed.data;
      }
      return const PublicReferralProgramsData();
    } catch (_) {
      return const PublicReferralProgramsData();
    }
  }

  Future<ReferralSummaryData> fetchReferralSummary() async {
    try {
      final res = await ApiClient.instance.get(AppEndpoints.referralMe);
      if (res.data is Map<String, dynamic>) {
        final parsed = ReferralSummaryResponse.fromJson(res.data as Map<String, dynamic>);
        return parsed.data;
      }
      return const ReferralSummaryData();
    } catch (_) {
      return const ReferralSummaryData();
    }
  }

  Future<ReferralProgressData> fetchReferralProgress() async {
    try {
      final res = await ApiClient.instance.get(AppEndpoints.referralMeProgress);
      if (res.data is Map<String, dynamic>) {
        final parsed = ReferralProgressResponse.fromJson(res.data as Map<String, dynamic>);
        return parsed.data;
      }
      return const ReferralProgressData();
    } catch (_) {
      return const ReferralProgressData();
    }
  }

  Future<WalletSummaryData> fetchWalletSummary() async {
    try {
      final res = await ApiClient.instance.get(AppEndpoints.walletSummary);
      if (res.data is Map<String, dynamic>) {
        final parsed = WalletSummaryResponse.fromJson(res.data as Map<String, dynamic>);
        return parsed.data;
      }
      return const WalletSummaryData();
    } catch (_) {
      return const WalletSummaryData();
    }
  }

  Future<WalletRewardsResponse> fetchWalletRewards({
    int page = 1,
    int limit = 10,
    String? program,
    String? status,
    String? rewardType,
    String? from,
    String? to,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };

    if (program != null && program.isNotEmpty && program != '--') {
      queryParams['program'] = program.toLowerCase();
    }
    if (status != null && status.isNotEmpty && status != '--') {
      queryParams['status'] = status.toLowerCase();
    }
    if (rewardType != null && rewardType.isNotEmpty && rewardType != '--') {
      queryParams['rewardType'] = rewardType;
    }
    if (from != null && from.trim().isNotEmpty) {
      queryParams['from'] = from.trim();
    }
    if (to != null && to.trim().isNotEmpty) {
      queryParams['to'] = to.trim();
    }

    try {
      final res = await ApiClient.instance.get(
        AppEndpoints.walletRewards,
        queryParameters: queryParams,
      );

      if (res.data is Map<String, dynamic>) {
        return WalletRewardsResponse.fromJson(res.data as Map<String, dynamic>);
      }
      return const WalletRewardsResponse(
        success: false,
        statusCode: 500,
        message: 'Invalid response format',
        data: WalletRewardsData(
          items: [],
          total: 0,
          page: 1,
          limit: 10,
          totalPages: 1,
        ),
      );
    } on DioException catch (e) {
      final errorMsg = (e.response?.data is Map)
          ? (e.response!.data['message'] ?? e.response!.data['error'])?.toString()
          : e.message;
      return WalletRewardsResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 500,
        message: errorMsg ?? 'Failed to fetch wallet rewards',
        data: const WalletRewardsData(
          items: [],
          total: 0,
          page: 1,
          limit: 10,
          totalPages: 1,
        ),
      );
    } catch (e) {
      return WalletRewardsResponse(
        success: false,
        statusCode: 500,
        message: e.toString(),
        data: const WalletRewardsData(
          items: [],
          total: 0,
          page: 1,
          limit: 10,
          totalPages: 1,
        ),
      );
    }
  }

  Future<WalletTransactionsResponse> fetchWalletTransactions({
    int page = 1,
    int limit = 20,
    String? walletType,
    String? transactionType,
    String? from,
    String? to,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };

    if (walletType != null && walletType.isNotEmpty && walletType != '--') {
      queryParams['walletType'] = walletType;
    }
    if (transactionType != null &&
        transactionType.isNotEmpty &&
        transactionType != '--') {
      queryParams['transactionType'] = transactionType;
    }
    if (from != null && from.trim().isNotEmpty) {
      queryParams['from'] = from.trim();
    }
    if (to != null && to.trim().isNotEmpty) {
      queryParams['to'] = to.trim();
    }

    try {
      final res = await ApiClient.instance.get(
        AppEndpoints.walletTransactions,
        queryParameters: queryParams,
      );

      if (res.data is Map<String, dynamic>) {
        return WalletTransactionsResponse.fromJson(
          res.data as Map<String, dynamic>,
        );
      }
      return const WalletTransactionsResponse(
        success: false,
        statusCode: 500,
        message: 'Invalid response format',
        data: WalletTransactionsData(
          items: [],
          total: 0,
          page: 1,
          limit: 20,
          totalPages: 1,
        ),
      );
    } on DioException catch (e) {
      final errorMsg = (e.response?.data is Map)
          ? (e.response!.data['message'] ?? e.response!.data['error'])?.toString()
          : e.message;
      return WalletTransactionsResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 500,
        message: errorMsg ?? 'Failed to fetch wallet transactions',
        data: const WalletTransactionsData(
          items: [],
          total: 0,
          page: 1,
          limit: 20,
          totalPages: 1,
        ),
      );
    } catch (e) {
      return WalletTransactionsResponse(
        success: false,
        statusCode: 500,
        message: e.toString(),
        data: const WalletTransactionsData(
          items: [],
          total: 0,
          page: 1,
          limit: 20,
          totalPages: 1,
        ),
      );
    }
  }

  Future<ReferredUsersResponse> fetchReferredUsers({
    int page = 1,
    int limit = 20,
    String? program,
    String? status,
    String? search,
    String? from,
    String? to,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };

    if (program != null && program.isNotEmpty && program != '--') {
      queryParams['program'] = program.toLowerCase();
    }
    if (status != null && status.isNotEmpty && status != '--') {
      queryParams['status'] = status.toLowerCase();
    }
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (from != null && from.trim().isNotEmpty) {
      queryParams['from'] = from.trim();
    }
    if (to != null && to.trim().isNotEmpty) {
      queryParams['to'] = to.trim();
    }

    try {
      final res = await ApiClient.instance.get(
        AppEndpoints.referralReferredUsers,
        queryParameters: queryParams,
      );

      if (res.data is Map) {
        final map = (res.data as Map).map(
          (k, v) => MapEntry(k.toString(), v),
        );
        return ReferredUsersResponse.fromJson(map);
      }
      return const ReferredUsersResponse(
        success: false,
        statusCode: 500,
        message: 'Invalid response format',
        data: ReferredUsersData(items: [], total: 0, page: 1, limit: 20, totalPages: 1),
      );
    } on DioException catch (e) {
      final errorMsg = (e.response?.data is Map)
          ? (e.response!.data['message'] ?? e.response!.data['error'])?.toString()
          : e.message;
      return ReferredUsersResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 500,
        message: errorMsg ?? 'Failed to fetch referred users',
        data: const ReferredUsersData(items: [], total: 0, page: 1, limit: 20, totalPages: 1),
      );
    } catch (e) {
      return ReferredUsersResponse(
        success: false,
        statusCode: 500,
        message: e.toString(),
        data: const ReferredUsersData(items: [], total: 0, page: 1, limit: 20, totalPages: 1),
      );
    }
  }

  /// Sends a referral invitation email via POST /api/referrals/invite.
  Future<ReferralInviteResponse> sendReferralInvite({
    required String email,
    String? message,
  }) async {
    try {
      final trimmedMessage = message?.trim();
      final payload = <String, dynamic>{
        'email': email.trim(),
        if (trimmedMessage != null && trimmedMessage.isNotEmpty)
          'message': trimmedMessage,
      };
      final res = await ApiClient.instance.post(
        AppEndpoints.referralInvite,
        data: payload,
      );
      if (res.data is Map) {
        final map = Map<String, dynamic>.from(res.data as Map);
        return ReferralInviteResponse.fromJson(map);
      }
      return const ReferralInviteResponse(
        success: false,
        statusCode: 500,
        message: 'Invalid response from server',
      );
    } on DioException catch (e) {
      return ReferralInviteResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 500,
        message: _extractDioErrorMessage(
          e,
          fallback: 'Failed to send referral invitation',
        ),
      );
    } catch (_) {
      return const ReferralInviteResponse(
        success: false,
        statusCode: 500,
        message: 'Something went wrong. Please try again.',
      );
    }
  }

  String _extractDioErrorMessage(
    DioException error, {
    required String fallback,
  }) {
    final data = error.response?.data;
    if (data is Map) {
      final rawMessage = data['message'];
      if (rawMessage is List) {
        final joined = rawMessage
            .map((e) => e?.toString().trim() ?? '')
            .where((s) => s.isNotEmpty)
            .join(', ');
        if (joined.isNotEmpty) return joined;
      } else if (rawMessage != null) {
        final text = rawMessage.toString().trim();
        if (text.isNotEmpty) return text;
      }
      final rawError = data['error']?.toString().trim();
      if (rawError != null && rawError.isNotEmpty) return rawError;
    } else if (data is String) {
      final trimmed = data.trim();
      if (trimmed.isNotEmpty && !trimmed.startsWith('<')) {
        return trimmed;
      }
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Request timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'Unable to connect to the server. Please check your internet connection.';
      default:
        final msg = error.message?.trim();
        if (msg != null && msg.isNotEmpty) return msg;
        return fallback;
    }
  }

  Future<CashbackQuoteData?> fetchCashbackQuote(String jobId) async {
    try {
      final res = await ApiClient.instance.get(
        AppEndpoints.walletCashbackQuote,
        queryParameters: {'jobId': jobId},
      );
      if (res.data is Map) {
        final parsed = CashbackQuoteResponse.fromJson(
          Map<String, dynamic>.from(res.data as Map),
        );
        return parsed.data;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
