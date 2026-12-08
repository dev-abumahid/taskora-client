import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/referral_overview_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/referral_program_settings_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/referral_report_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/referral_revenue_report_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_reward_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_fraud_flag_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/admin_referral_connection_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/wallet_adjustment_model.dart';

final adminReferralApiServiceProvider = Provider<AdminReferralApiService>((ref) {
  return AdminReferralApiService();
});

class AdminReferralApiService {
  Future<ReferralProgramSettingsModel> getProgramSettings(String program) async {
    try {
      final endpoint = AppEndpoints.adminReferralSettings.replaceAll(
        '{program}',
        program,
      );
      final response = await ApiClient.instance.get(endpoint);
      final responseData = response.data as Map<String, dynamic>;
      final data = responseData['data'] as Map<String, dynamic>;
      return ReferralProgramSettingsModel.fromJson(data);
    } catch (e) {
      debugPrint('AdminReferralApiService Error (getProgramSettings $program): $e');
      rethrow;
    }
  }

  Future<ReferralProgramSettingsModel> updateProgramSettings({
    required String program,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final endpoint = AppEndpoints.adminReferralSettings.replaceAll(
        '{program}',
        program,
      );
      final response = await ApiClient.instance.put(
        endpoint,
        data: payload,
      );
      final responseData = response.data as Map<String, dynamic>;
      final data = responseData['data'] as Map<String, dynamic>;
      return ReferralProgramSettingsModel.fromJson(data);
    } catch (e) {
      debugPrint('AdminReferralApiService Error (updateProgramSettings $program): $e');
      rethrow;
    }
  }

  Future<ReferralOverviewModel> getReferralOverview({
    required String from,
    required String to,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminReferralOverview,
        queryParameters: {'from': from, 'to': to},
      );
      final responseData = response.data as Map<String, dynamic>;
      final data = responseData['data'] as Map<String, dynamic>;
      return ReferralOverviewModel.fromJson(data);
    } catch (e) {
      debugPrint('AdminReferralApiService Error (getReferralOverview): $e');
      rethrow;
    }
  }

  Future<ReferralRevenueReportModel> getReferralRevenueReport({
    required String from,
    required String to,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.adminReferralRevenueReport,
        queryParameters: {'from': from, 'to': to},
      );
      final responseData = response.data as Map<String, dynamic>;
      final data = responseData['data'] as Map<String, dynamic>;
      return ReferralRevenueReportModel.fromJson(data);
    } catch (e) {
      debugPrint('AdminReferralApiService Error (getReferralRevenueReport): $e');
      rethrow;
    }
  }

  Future<ReferralReportResponseModel> getReferralReport({
    String? program,
    required String from,
    required String to,
    String format = 'csv',
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'from': from,
        'to': to,
        'format': format,
      };
      if (program != null && program.isNotEmpty) {
        queryParams['program'] = program;
      }
      final response = await ApiClient.instance.get(
        AppEndpoints.adminReferralReports,
        queryParameters: queryParams,
      );
      final responseData = response.data as Map<String, dynamic>;
      final data = responseData['data'] as Map<String, dynamic>;
      return ReferralReportResponseModel.fromJson(data);
    } catch (e) {
      debugPrint('AdminReferralApiService Error (getReferralReport): $e');
      rethrow;
    }
  }

  Future<AdminReferralRewardsResponseModel> getRewards({
    int page = 1,
    int limit = 10,
    String? program,
    String? status,
    String? rewardType,
    String? from,
    String? to,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (program != null && program.isNotEmpty && program != '--') {
        queryParams['program'] = program;
      }
      if (status != null && status.isNotEmpty && status != '--') {
        queryParams['status'] = status;
      }
      if (rewardType != null && rewardType.isNotEmpty && rewardType != '--') {
        queryParams['rewardType'] = rewardType;
      }
      if (from != null && from.isNotEmpty) {
        queryParams['from'] = from;
      }
      if (to != null && to.isNotEmpty) {
        queryParams['to'] = to;
      }

      final response = await ApiClient.instance.get(
        AppEndpoints.adminReferralRewards,
        queryParameters: queryParams,
      );
      final responseData = response.data as Map<String, dynamic>;
      final data = responseData['data'] as Map<String, dynamic>;
      return AdminReferralRewardsResponseModel.fromJson(data);
    } catch (e) {
      debugPrint('AdminReferralApiService Error (getRewards): $e');
      rethrow;
    }
  }

  Future<AdminRewardDetailModel> getRewardById(String id) async {
    try {
      final endpoint = AppEndpoints.adminReferralRewardById.replaceAll('{id}', id);
      final response = await ApiClient.instance.get(endpoint);
      final responseData = response.data as Map<String, dynamic>;
      final data = responseData['data'] as Map<String, dynamic>;
      return AdminRewardDetailModel.fromJson(data);
    } catch (e) {
      debugPrint('AdminReferralApiService Error (getRewardById $id): $e');
      rethrow;
    }
  }

  Future<void> holdReward(String id, {required String reason}) async {
    try {
      final endpoint =
          AppEndpoints.adminReferralRewardHold.replaceAll('{id}', id);
      await ApiClient.instance.post(
        endpoint,
        data: {'reason': reason},
      );
    } catch (e) {
      debugPrint('AdminReferralApiService Error (holdReward $id): $e');
      rethrow;
    }
  }

  Future<void> approveReward(String id, {String? reason}) async {
    try {
      final endpoint =
          AppEndpoints.adminReferralRewardApprove.replaceAll('{id}', id);
      await ApiClient.instance.post(
        endpoint,
        data: reason != null && reason.trim().isNotEmpty
            ? {'reason': reason.trim()}
            : {'reason': 'Approved by admin'},
      );
    } catch (e) {
      debugPrint('AdminReferralApiService Error (approveReward $id): $e');
      rethrow;
    }
  }

  Future<void> rejectReward(String id, {required String reason}) async {
    try {
      final endpoint =
          AppEndpoints.adminReferralRewardReject.replaceAll('{id}', id);
      await ApiClient.instance.post(
        endpoint,
        data: {'reason': reason},
      );
    } catch (e) {
      debugPrint('AdminReferralApiService Error (rejectReward $id): $e');
      rethrow;
    }
  }

  Future<AdminReferralFraudFlagResponseModel> getFraudFlags({
    int page = 1,
    int limit = 10,
    String? status,
    String? riskLevel,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (status != null && status != '--' && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      if (riskLevel != null && riskLevel != '--' && riskLevel.isNotEmpty) {
        queryParams['riskLevel'] = riskLevel;
      }

      final response = await ApiClient.instance.get(
        AppEndpoints.adminReferralFraudFlags,
        queryParameters: queryParams,
      );

      final data = response.data['data'] as Map<String, dynamic>;
      return AdminReferralFraudFlagResponseModel.fromJson(data);
    } catch (e) {
      debugPrint('AdminReferralApiService Error (getFraudFlags): $e');
      rethrow;
    }
  }

  Future<void> reviewFraudFlag(
    String id, {
    required String status,
    required String resolutionNote,
    required bool unholdReward,
  }) async {
    try {
      final endpoint =
          AppEndpoints.adminReferralFraudFlagReview.replaceAll('{id}', id);
      await ApiClient.instance.patch(
        endpoint,
        data: {
          'status': status,
          'resolutionNote': resolutionNote,
          'unholdReward': unholdReward,
        },
      );
    } catch (e) {
      debugPrint('AdminReferralApiService Error (reviewFraudFlag $id): $e');
      rethrow;
    }
  }

  Future<AdminReferralListResponseModel> getReferrals({
    int page = 1,
    int limit = 10,
    String? program,
    String? status,
    String? search,
    String? from,
    String? to,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (program != null && program != '--' && program.isNotEmpty) {
        queryParams['program'] = program;
      }
      if (status != null && status != '--' && status.isNotEmpty) {
        queryParams['status'] = status;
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

      final response = await ApiClient.instance.get(
        AppEndpoints.adminReferrals,
        queryParameters: queryParams,
      );

      final data = response.data['data'] as Map<String, dynamic>;
      return AdminReferralListResponseModel.fromJson(data);
    } catch (e) {
      debugPrint('AdminReferralApiService Error (getReferrals): $e');
      rethrow;
    }
  }

  Future<AdminReferralItemModel> getReferralById(String id) async {
    try {
      final endpoint = AppEndpoints.adminReferralById.replaceAll('{id}', id);
      final response = await ApiClient.instance.get(endpoint);
      final data = response.data['data'] as Map<String, dynamic>;
      final referralData = (data['referral'] ?? data) as Map<String, dynamic>;
      return AdminReferralItemModel.fromJson(referralData);
    } catch (e) {
      debugPrint('AdminReferralApiService Error (getReferralById $id): $e');
      rethrow;
    }
  }

  Future<List<WalletAdjustableUser>> searchAdjustableUsers({
    required String role,
    String? search,
    int limit = 15,
  }) async {
    try {
      final isProvider = role.toLowerCase() == 'provider';
      final endpoint = isProvider
          ? AppEndpoints.adminProviders
          : AppEndpoints.adminSeekers;

      final queryParams = <String, dynamic>{
        'page': 1,
        'limit': limit,
      };
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final response = await ApiClient.instance.get(
        endpoint,
        queryParameters: queryParams,
      );

      final responseData = response.data as Map<String, dynamic>;
      final data = responseData['data'] as Map<String, dynamic>? ?? {};
      final items = (data['items'] as List<dynamic>?) ?? [];

      return items.map((raw) {
        final itemMap = raw as Map<String, dynamic>;
        return isProvider
            ? WalletAdjustableUser.fromProviderJson(itemMap)
            : WalletAdjustableUser.fromSeekerJson(itemMap);
      }).toList();
    } catch (e) {
      debugPrint('AdminReferralApiService Error (searchAdjustableUsers $role): $e');
      rethrow;
    }
  }

  Future<void> adjustWallet({
    required String userId,
    required String walletType,
    required String direction,
    required String balanceBucket,
    required double amount,
    required String reason,
  }) async {
    try {
      final endpoint =
          AppEndpoints.adminWalletAdjustments.replaceAll('{userId}', userId);
      await ApiClient.instance.post(
        endpoint,
        data: {
          'walletType': walletType,
          'direction': direction,
          'balanceBucket': balanceBucket,
          'amount': amount,
          'reason': reason,
        },
      );
    } catch (e) {
      debugPrint('AdminReferralApiService Error (adjustWallet $userId): $e');
      rethrow;
    }
  }
}
