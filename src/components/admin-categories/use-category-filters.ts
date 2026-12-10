import { PAGE_SIZES } from "@/components/admin-shared/page-sizes";
import type { T_admin_categories_query } from "@/types/admin-category";
import { useSearchParams } from "react-router";

const DEFAULT_LIMIT = PAGE_SIZES[0];

type FilterUpdate = Partial<
  Pick<T_admin_categories_query, "page" | "limit">
> & {
  search?: string;
};

/** Page, page size and search of the category list, kept in the URL. */
export function useCategoryFilters() {
  const [params, setParams] = useSearchParams();

  const limit =
    PAGE_SIZES.find((size) => size === Number(params.get("limit"))) ??
    DEFAULT_LIMIT;
  const search = params.get("search") ?? "";
  const query: T_admin_categories_query = {
    page: Math.max(Number(params.get("page")) || 1, 1),
    limit,
    search: search || undefined,
  };

  /** A new search or page size goes back to page 1. */
  const update = (next: FilterUpdate) =>
    setParams(
      (current) => {
        const result = new URLSearchParams(current);
        const entries = {
          page: (next.page ?? 1) > 1 ? String(next.page) : "",
          limit:
            (next.limit ?? limit) !== DEFAULT_LIMIT
              ? String(next.limit ?? limit)
              : "",
          search: next.search ?? search,
        };
        for (const [key, value] of Object.entries(entries)) {
          if (value) result.set(key, value);
          else result.delete(key);
        }
        return result;
      },
      { replace: true },
    );

  return { query, search, update };
}
