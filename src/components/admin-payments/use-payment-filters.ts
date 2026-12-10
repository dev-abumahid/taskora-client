import type {
  T_admin_payment_type,
  T_admin_payments_query,
} from "@/types/admin";
import { useSearchParams } from "react-router";

const TYPES: T_admin_payment_type[] = ["payment", "refund"];

const inRange = (value: string | null, max: number) => {
  const number = Number(value);
  return number >= 1 && number <= max ? number : undefined;
};

type FilterUpdate = {
  page?: number;
  type?: T_admin_payment_type;
  month?: number;
  week?: number;
};

/**
 * Payment filters in the URL. Choosing a month clears the week and vice
 * versa (as in Flutter); changing a filter goes back to page 1.
 */
export function usePaymentFilters() {
  const [params, setParams] = useSearchParams();

  const query: T_admin_payments_query = {
    page: Math.max(Number(params.get("page")) || 1, 1),
    type: TYPES.find((type) => type === params.get("type")),
    month: inRange(params.get("month"), 12),
    week: inRange(params.get("week"), 53),
  };

  const write = (next: T_admin_payments_query) =>
    setParams(
      (current) => {
        const result = new URLSearchParams(current);
        const entries = {
          page: next.page > 1 ? String(next.page) : undefined,
          type: next.type,
          month: next.month ? String(next.month) : undefined,
          week: next.week ? String(next.week) : undefined,
        };
        for (const [key, value] of Object.entries(entries)) {
          if (value) result.set(key, value);
          else result.delete(key);
        }
        return result;
      },
      { replace: true },
    );

  const update = (change: FilterUpdate) =>
    write({
      page: change.page ?? 1,
      type: change.type ?? query.type,
      month: change.week ? undefined : (change.month ?? query.month),
      week: change.month ? undefined : (change.week ?? query.week),
    });

  const reset = () => write({ page: 1 });
  const hasFilters = Boolean(query.type || query.month || query.week);

  return { query, update, reset, hasFilters };
}
