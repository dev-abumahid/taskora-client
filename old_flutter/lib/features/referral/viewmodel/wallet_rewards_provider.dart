import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/wallet_rewards_models.dart';

export 'package:service_marketplace_au_frontend/features/referral/model/wallet_rewards_models.dart';

class WalletRewardsQuery {
  final String program; // 'provider' or 'seeker'
  final String? status;
  final String? rewardType;
  final int page;
  final int limit;

  const WalletRewardsQuery({
    required this.program,
    this.status,
    this.rewardType,
    this.page = 1,
    this.limit = 10,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletRewardsQuery &&
          runtimeType == other.runtimeType &&
          program == other.program &&
          status == other.status &&
          rewardType == other.rewardType &&
          page == other.page &&
          limit == other.limit;

  @override
  int get hashCode => Object.hash(program, status, rewardType, page, limit);

  WalletRewardsQuery copyWith({
    String? program,
    String? status,
    bool clearStatus = false,
    String? rewardType,
    bool clearRewardType = false,
    int? page,
    int? limit,
  }) {
    return WalletRewardsQuery(
      program: program ?? this.program,
      status: clearStatus ? null : (status ?? this.status),
      rewardType: clearRewardType ? null : (rewardType ?? this.rewardType),
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }
}

final walletRewardsProvider =
    FutureProvider.autoDispose.family<WalletRewardsResponse, WalletRewardsQuery>(
  (ref, query) async {
    final repo = ref.watch(referralRepositoryProvider);
    return repo.fetchWalletRewards(
      page: query.page,
      limit: query.limit,
      program: query.program,
      status: query.status,
      rewardType: query.rewardType,
    );
  },
);
