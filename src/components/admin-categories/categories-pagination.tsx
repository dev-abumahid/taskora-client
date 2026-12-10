import { Button } from "@/components/ui/button";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import type { T_admin_categories_page } from "@/types/admin-category";
import { CATEGORY_PAGE_SIZES } from "./use-category-filters";

type CategoriesPaginationProps = {
  /** The loaded page; its `limit` is the page size asked for. */
  list: T_admin_categories_page;
  limit: number;
  disabled: boolean;
  onPageChange: (page: number) => void;
  onLimitChange: (limit: number) => void;
};

/**
 * "Showing x to y of z", page size and Previous / Next. Without an exact total
 * from the API it shows "Page n" and enables Next while pages come back full.
 */
export function CategoriesPagination({
  list,
  limit,
  disabled,
  onPageChange,
  onLimitChange,
}: CategoriesPaginationProps) {
  const shown = list.items.length;
  const start = shown ? (list.page - 1) * limit + 1 : 0;
  const end = shown ? start + shown - 1 : 0;
  const canNext = list.hasMore || list.page < list.totalPages;

  return (
    <nav
      aria-label="Pagination"
      className="flex flex-col gap-3 border-t px-4 py-3 sm:flex-row sm:items-center sm:justify-between sm:px-6"
    >
      <p className="text-xs text-muted-foreground">
        {shown === 0
          ? "No categories to display"
          : list.hasExactTotal
            ? `Showing ${start} to ${end} of ${list.total} categories`
            : `Showing ${start} to ${end} categories`}
      </p>

      <div className="flex flex-wrap items-center justify-between gap-3 sm:justify-end">
        <div className="flex items-center gap-2 text-xs text-muted-foreground">
          <span id="category-page-size">Per page</span>
          <Select
            value={String(limit)}
            onValueChange={(value) => onLimitChange(Number(value))}
            disabled={disabled}
          >
            <SelectTrigger
              size="sm"
              aria-labelledby="category-page-size"
              className="w-18"
            >
              <SelectValue />
            </SelectTrigger>
            <SelectContent position="popper">
              {CATEGORY_PAGE_SIZES.map((size) => (
                <SelectItem key={size} value={String(size)}>
                  {size}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>

        <div className="flex items-center gap-2">
          <Button
            type="button"
            variant="outline"
            size="sm"
            disabled={disabled || list.page <= 1}
            onClick={() => onPageChange(list.page - 1)}
          >
            Previous
          </Button>
          <span
            aria-current="page"
            className="min-w-14 rounded-md border border-primary/25 bg-primary/10 px-2.5 py-1 text-center text-xs font-bold text-primary"
          >
            {list.hasExactTotal
              ? `${list.page} / ${Math.max(list.totalPages, 1)}`
              : `Page ${list.page}`}
          </span>
          <Button
            type="button"
            variant="outline"
            size="sm"
            disabled={disabled || !canNext}
            onClick={() => onPageChange(list.page + 1)}
          >
            Next
          </Button>
        </div>
      </div>
    </nav>
  );
}
