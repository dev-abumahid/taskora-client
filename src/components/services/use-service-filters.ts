import { useMemo } from "react";
import { useSearchParams } from "react-router";
import {
  FILTER_KEYS,
  filtersFromParams,
  type ServiceFilters,
} from "./service-filters";

/** Explore Services filters, stored in the URL so results can be shared. */
export function useServiceFilters() {
  const [searchParams, setSearchParams] = useSearchParams();
  const filters = useMemo(
    () => filtersFromParams(searchParams),
    [searchParams],
  );

  const setFilters = (next: Partial<ServiceFilters>) => {
    setSearchParams(
      (current) => {
        const params = new URLSearchParams(current);
        for (const key of FILTER_KEYS) {
          if (!(key in next)) continue;
          const value = next[key]?.trim();
          if (value) params.set(key, value);
          else params.delete(key);
        }
        return params;
      },
      { replace: true },
    );
  };

  return { filters, setFilters };
}
