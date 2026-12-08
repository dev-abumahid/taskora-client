import type { T_feed_query } from "@/types/provider";
import { useMemo } from "react";
import { useSearchParams } from "react-router";
import {
  applyFeedQuery,
  EMPTY_FEED_QUERY,
  feedQueryFromParams,
} from "./feed-filters";

/** Feed filters, kept in the URL so the list survives a refresh. */
export function useFeedFilters() {
  const [params, setParams] = useSearchParams();
  const query = useMemo(() => feedQueryFromParams(params), [params]);

  const setQuery = (next: Partial<T_feed_query>) =>
    setParams((current) => applyFeedQuery(current, next), { replace: true });

  const clearAll = () => setQuery(EMPTY_FEED_QUERY);

  return { query, setQuery, clearAll };
}
