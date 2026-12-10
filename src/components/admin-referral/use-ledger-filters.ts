import { PAGE_SIZES } from "@/components/admin-shared/page-sizes";
import type { T_date_range } from "@/components/provider-referrals/date-range";
import { useSearchParams } from "react-router";
import { oneOf } from "./referral-options";

const DAY = /^\d{4}-\d{2}-\d{2}$/;

/** Allowed values of each select filter, keyed by its query param. */
type Selects = Record<string, readonly string[]>;

type SelectValues<S extends Selects> = { [K in keyof S]?: S[K][number] };

type LedgerUpdate<S extends Selects> = {
  page?: number;
  limit?: number;
  search?: string;
  range?: T_date_range | null;
} & { [K in keyof S]?: string };

/**
 * Page, page size, search, select filters and a date range of an admin
 * ledger, kept in the URL. Any change but the page goes back to page 1.
 */
export function useLedgerFilters<S extends Selects>(selects: S) {
  const [params, setParams] = useSearchParams();
  const from = params.get("from") ?? "";
  const to = params.get("to") ?? "";
  const range: T_date_range | null =
    DAY.test(from) && DAY.test(to) ? { from, to } : null;

  const values = Object.fromEntries(
    Object.entries(selects).map(([key, allowed]) => [
      key,
      oneOf(allowed, params.get(key)),
    ]),
  ) as SelectValues<S>;

  const page = Math.max(Number(params.get("page")) || 1, 1);
  const limit =
    PAGE_SIZES.find((size) => size === Number(params.get("limit"))) ??
    PAGE_SIZES[0];
  const search = params.get("search") ?? "";

  const update = (change: LedgerUpdate<S>) =>
    setParams(
      (current) => {
        const next = new URLSearchParams(current);
        const set = (key: string, value: string | undefined) =>
          value ? next.set(key, value) : next.delete(key);
        const nextRange = change.range !== undefined ? change.range : range;
        const nextLimit = change.limit ?? limit;
        const nextPage = change.page ?? 1;

        set("page", nextPage > 1 ? String(nextPage) : undefined);
        set(
          "limit",
          nextLimit !== PAGE_SIZES[0] ? String(nextLimit) : undefined,
        );
        set("search", (change.search ?? search).trim());
        for (const [key, allowed] of Object.entries(selects)) {
          const value = (change as Record<string, string | undefined>)[key];
          set(key, oneOf(allowed, value ?? values[key] ?? ""));
        }
        set("from", nextRange?.from);
        set("to", nextRange?.to);
        return next;
      },
      { replace: true },
    );

  const hasFilters = Boolean(
    search.trim() || range || Object.values(values).some(Boolean),
  );

  const reset = () =>
    update({
      search: "",
      range: null,
      ...Object.fromEntries(Object.keys(selects).map((key) => [key, ""])),
    } as LedgerUpdate<S>);

  return {
    page,
    limit,
    search,
    values,
    range,
    hasFilters,
    update,
    reset,
  };
}
