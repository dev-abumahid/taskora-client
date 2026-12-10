import { useSearchParams } from "react-router";

/** The contacts search, kept in `?q=`. */
export function useChatSearch() {
  const [params, setParams] = useSearchParams();
  const search = params.get("q") ?? "";

  const setSearch = (next: string) =>
    setParams(
      (current) => {
        const result = new URLSearchParams(current);
        if (next) result.set("q", next);
        else result.delete("q");
        return result;
      },
      { replace: true },
    );

  return [search, setSearch] as const;
}
