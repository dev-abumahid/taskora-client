import {
  toDay,
  type T_date_range,
} from "@/components/provider-referrals/date-range";
import { useSearchParams } from "react-router";

const DAY = /^\d{4}-\d{2}-\d{2}$/;

/** The last `days` days, ending today. */
export function lastDays(days: number): T_date_range {
  const from = new Date();
  from.setDate(from.getDate() - (days - 1));
  return { from: toDay(from), to: toDay(new Date()) };
}

/**
 * Date range of the referral analytics, kept in `?from=&to=`. Defaults to
 * the last 7 days, like the Flutter overview.
 */
export function useReferralRange() {
  const [params, setParams] = useSearchParams();
  const from = params.get("from") ?? "";
  const to = params.get("to") ?? "";
  const range: T_date_range =
    DAY.test(from) && DAY.test(to) && from <= to ? { from, to } : lastDays(7);

  /** `null` goes back to the default range. */
  const setRange = (next: T_date_range | null) =>
    setParams(
      (current) => {
        const result = new URLSearchParams(current);
        if (next) {
          result.set("from", next.from);
          result.set("to", next.to);
        } else {
          result.delete("from");
          result.delete("to");
        }
        return result;
      },
      { replace: true },
    );

  return [range, setRange] as const;
}
