import type { T_admin_referrals_query } from "@/types/admin-referral";
import { PROGRAMS, REFERRAL_STATUSES } from "./referral-options";
import { useLedgerFilters } from "./use-ledger-filters";

const SELECTS = { program: PROGRAMS, status: REFERRAL_STATUSES };

/** Page, size, search, program, status and dates of the referral ledger. */
export function useReferralListFilters() {
  const { page, limit, search, values, range, ...rest } =
    useLedgerFilters(SELECTS);
  const query: T_admin_referrals_query = {
    page,
    limit,
    search: search.trim() || undefined,
    ...values,
    ...(range ?? {}),
  };
  return { query, range, ...rest };
}
