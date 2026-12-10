import type {
  T_admin_reward,
  T_admin_rewards_query,
} from "@/types/admin-referral";
import { PROGRAMS } from "./referral-options";
import { REWARD_STATUSES, REWARD_TYPES } from "./reward-options";
import { useLedgerFilters } from "./use-ledger-filters";

const SELECTS = {
  program: PROGRAMS,
  status: REWARD_STATUSES,
  rewardType: REWARD_TYPES,
};

/**
 * Filters of the rewards ledger. The API has no search, so — as in the
 * Flutter app — the search only narrows the loaded page.
 */
export function useRewardFilters() {
  const { page, limit, search, values, range, ...rest } =
    useLedgerFilters(SELECTS);
  const query: T_admin_rewards_query = {
    page,
    limit,
    ...values,
    ...(range ?? {}),
  };

  const term = search.trim().toLowerCase();
  const matches = (reward: T_admin_reward) =>
    !term ||
    [
      reward.user?.email,
      reward.user?.referralCode,
      reward.id,
      reward.rewardType,
    ].some((value) => value?.toLowerCase().includes(term));

  return { query, search, range, matches, ...rest };
}
