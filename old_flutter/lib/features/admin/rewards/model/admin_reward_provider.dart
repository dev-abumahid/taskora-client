import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'admin_reward_config.dart';

final adminRewardConfigProvider =
    NotifierProvider<AdminRewardConfigNotifier, AdminRewardConfig>(
      AdminRewardConfigNotifier.new,
    );

class AdminRewardConfigNotifier extends Notifier<AdminRewardConfig> {
  @override
  AdminRewardConfig build() {
    return const AdminRewardConfig(
      seekerReferralAmount: 10.00,
      seekerFirstTaskBonus: 15.00,
      providerRegistrationBonus: 25.00,
      providerReferralBonus: 15.00,
      taskoraFeePercentage: 1.99,
      cashbackExpiryDays: 90,
      lockPeriodStartDays: 7,
      lockPeriodEndDays: 14,
      minQualifyingTaskAmount: 100.00,
    );
  }

  void updateConfig(AdminRewardConfig newConfig) {
    state = newConfig;
  }
}
