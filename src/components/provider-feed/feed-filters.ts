import type { T_feed_query } from "@/types/provider";

/**
 * Price slider bounds (AppConstants.min/maxDefaultPrice in Flutter:
 * $30 in production, $2 while developing).
 */
export const PRICE_BOUNDS = {
  min: import.meta.env.PROD ? 30 : 2,
  max: 3000,
} as const;

export type PriceRange = [min: number, max: number];

const TEXT_KEYS = ["search", "locationText", "categoryId"] as const;
const PRICE_KEYS = ["minPrice", "maxPrice"] as const;

function toPrice(value: string | null) {
  if (value === null || value === "") return undefined;
  const price = Number(value);
  return Number.isFinite(price) ? price : undefined;
}

export function feedQueryFromParams(params: URLSearchParams): T_feed_query {
  const query: T_feed_query = {};
  for (const key of TEXT_KEYS) {
    const value = params.get(key)?.trim();
    if (value) query[key] = value;
  }
  for (const key of PRICE_KEYS) {
    const value = toPrice(params.get(key));
    if (value !== undefined) query[key] = value;
  }
  return query;
}

/** Writes the changed filters into the URL params ("" / undefined removes). */
export function applyFeedQuery(
  params: URLSearchParams,
  next: Partial<T_feed_query>,
) {
  const result = new URLSearchParams(params);
  for (const [key, value] of Object.entries(next)) {
    const text = value === undefined ? "" : String(value).trim();
    if (text) result.set(key, text);
    else result.delete(key);
  }
  return result;
}

/** The slider position for the current filters (bounds when unset). */
export function priceRangeOf(query: T_feed_query): PriceRange {
  return [
    query.minPrice ?? PRICE_BOUNDS.min,
    query.maxPrice ?? PRICE_BOUNDS.max,
  ];
}

export const EMPTY_FEED_QUERY: Required<Record<keyof T_feed_query, undefined>> =
  {
    search: undefined,
    locationText: undefined,
    categoryId: undefined,
    minPrice: undefined,
    maxPrice: undefined,
  };
