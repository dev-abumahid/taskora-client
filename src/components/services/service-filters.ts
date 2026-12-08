import type { T_job_query } from "@/types/service";

/** Value used by the selects for "no filter" (Radix Select can't use ""). */
export const ALL = "all";

export const PRICE_RANGES = [
  { value: "under-100", label: "Under $100", maxPrice: 100 },
  { value: "100-200", label: "$100 - $200", minPrice: 100, maxPrice: 200 },
  { value: "200-400", label: "$200 - $400", minPrice: 200, maxPrice: 400 },
  { value: "over-400", label: "Over $400", minPrice: 400 },
] as const;

export type ServiceFilters = {
  search: string;
  locationText: string;
  categoryId: string;
  price: string;
};

/** URL search param names; `categoryId` and `locationText` match the hero search. */
export const FILTER_KEYS: (keyof ServiceFilters)[] = [
  "search",
  "locationText",
  "categoryId",
  "price",
];

export function filtersFromParams(params: URLSearchParams): ServiceFilters {
  return {
    search: params.get("search") ?? "",
    locationText: params.get("locationText") ?? "",
    categoryId: params.get("categoryId") ?? "",
    price: params.get("price") ?? "",
  };
}

/** Converts the filters into GET /jobs/explore query params. */
export function filtersToJobQuery(filters: ServiceFilters): T_job_query {
  const range = PRICE_RANGES.find((item) => item.value === filters.price);
  const query: T_job_query = {
    search: filters.search || undefined,
    locationText: filters.locationText || undefined,
    categoryId: filters.categoryId || undefined,
  };
  if (range && "minPrice" in range) query.minPrice = range.minPrice;
  if (range && "maxPrice" in range) query.maxPrice = range.maxPrice;
  return query;
}
