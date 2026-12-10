import type {
  T_admin_fraud_flag,
  T_admin_fraud_flags_query,
} from "@/types/admin-referral";
import { FLAG_STATUSES, RISK_LEVELS } from "./fraud-flag-options";
import { useLedgerFilters } from "./use-ledger-filters";

const SELECTS = { status: FLAG_STATUSES, riskLevel: RISK_LEVELS };

/**
 * Filters of the fraud flag ledger. The API has no search, so — as in the
 * Flutter app — the search only narrows the loaded page.
 */
export function useFraudFlagFilters() {
  const { page, limit, search, values, ...rest } = useLedgerFilters(SELECTS);
  const query: T_admin_fraud_flags_query = { page, limit, ...values };

  const term = search.trim().toLowerCase();
  const matches = (flag: T_admin_fraud_flag) =>
    !term ||
    [
      flag.user?.email,
      flag.relatedUser?.email,
      flag.user?.referralCode,
      flag.relatedUser?.referralCode,
      flag.rule,
      flag.id,
    ].some((value) => value?.toLowerCase().includes(term));

  return { query, search, matches, ...rest };
}
