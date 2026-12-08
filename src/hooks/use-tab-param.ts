import { useSearchParams } from "react-router";

/** The open tab, kept in `?tab=` so it survives a refresh. */
export function useTabParam<T extends string>(tabs: readonly T[], fallback: T) {
  const [params, setParams] = useSearchParams();
  const raw = params.get("tab");
  const tab = tabs.find((value) => value === raw) ?? fallback;

  const setTab = (next: T) =>
    setParams(
      (current) => {
        const result = new URLSearchParams(current);
        result.set("tab", next);
        return result;
      },
      { replace: true },
    );

  return [tab, setTab] as const;
}
