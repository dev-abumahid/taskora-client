import { useSearchParams } from "react-router";

/** Month filter (1–12) kept in `?month=`; `undefined` means all months. */
export function useMonthParam() {
  const [params, setParams] = useSearchParams();
  const raw = Number(params.get("month"));
  const month = raw >= 1 && raw <= 12 ? raw : undefined;

  const setMonth = (next: number | undefined) =>
    setParams(
      (current) => {
        const result = new URLSearchParams(current);
        if (next) result.set("month", String(next));
        else result.delete("month");
        return result;
      },
      { replace: true },
    );

  return [month, setMonth] as const;
}
