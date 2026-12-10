import { Button } from "@/components/ui/button";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { useId } from "react";
import { PAGE_SIZES } from "./page-sizes";

type PageSizePaginationProps = {
  page: number;
  totalPages: number;
  /** Rows on this page. */
  shown: number;
  /** All rows; omitted when the API doesn't send a total. */
  total?: number;
  limit: number;
  /** Plural name of the rows, e.g. "referrals". */
  noun: string;
  /** Next is enabled while this is true, even past `totalPages`. */
  hasMore?: boolean;
  disabled: boolean;
  onPageChange: (page: number) => void;
  onLimitChange: (limit: number) => void;
};

/**
 * "Showing x to y of z", a page-size picker and Previous / page / Next.
 * Without a total it shows "Page n" and relies on `hasMore`.
 */
export function PageSizePagination({
  page,
  totalPages,
  shown,
  total,
  limit,
  noun,
  hasMore = false,
  disabled,
  onPageChange,
  onLimitChange,
}: PageSizePaginationProps) {
  const sizeLabel = useId();
  const start = shown ? (page - 1) * limit + 1 : 0;
  const end = shown ? start + shown - 1 : 0;
  const canNext = hasMore || page < totalPages;

  return (
    <nav
      aria-label="Pagination"
      className="flex flex-col gap-3 border-t px-4 py-3 sm:flex-row sm:items-center sm:justify-between sm:px-6"
    >
      <p className="text-xs text-muted-foreground">
        {shown === 0
          ? `No ${noun} to display`
          : total !== undefined
            ? `Showing ${start} to ${end} of ${total} ${noun}`
            : `Showing ${start} to ${end} ${noun}`}
      </p>

      <div className="flex flex-wrap items-center justify-between gap-3 sm:justify-end">
        <div className="flex items-center gap-2 text-xs text-muted-foreground">
          <span id={sizeLabel}>Per page</span>
          <Select
            value={String(limit)}
            onValueChange={(value) => onLimitChange(Number(value))}
            disabled={disabled}
          >
            <SelectTrigger
              size="sm"
              aria-labelledby={sizeLabel}
              className="w-18"
            >
              <SelectValue />
            </SelectTrigger>
            <SelectContent position="popper">
              {PAGE_SIZES.map((size) => (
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
            disabled={disabled || page <= 1}
            onClick={() => onPageChange(page - 1)}
          >
            Previous
          </Button>
          <span
            aria-current="page"
            className="min-w-14 rounded-md border border-primary/25 bg-primary/10 px-2.5 py-1 text-center text-xs font-bold text-primary"
          >
            {total !== undefined
              ? `${page} / ${Math.max(totalPages, 1)}`
              : `Page ${page}`}
          </span>
          <Button
            type="button"
            variant="outline"
            size="sm"
            disabled={disabled || !canNext}
            onClick={() => onPageChange(page + 1)}
          >
            Next
          </Button>
        </div>
      </div>
    </nav>
  );
}
