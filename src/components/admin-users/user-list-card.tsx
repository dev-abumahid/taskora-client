import { PaginationBar } from "@/components/provider-referrals/pagination-bar";
import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { cn } from "@/lib/utils";
import type { ReactNode } from "react";

type UserListCardProps = {
  isLoading: boolean;
  isFetching: boolean;
  isError: boolean;
  isEmpty: boolean;
  onRetry: () => void;
  errorMessage: string;
  emptyMessage: string;
  /** Current page and page count, once loaded. */
  pagination?: { page: number; totalPages: number };
  onPageChange?: (page: number) => void;
  /** Shown above the states, e.g. a title and search. */
  header?: ReactNode;
  /** Replaces the default pager, e.g. one with a page-size picker. */
  footer?: ReactNode;
  /** The table. */
  children: ReactNode;
};

/** Bordered card around an admin user table, with its states and pager. */
export function UserListCard({
  isLoading,
  isFetching,
  isError,
  isEmpty,
  onRetry,
  errorMessage,
  emptyMessage,
  pagination,
  onPageChange,
  header,
  footer,
  children,
}: UserListCardProps) {
  return (
    <div className="overflow-hidden rounded-xl border bg-card shadow-xs">
      {header}
      <QueryState
        isLoading={isLoading}
        isError={isError}
        isEmpty={isEmpty}
        onRetry={onRetry}
        loading={
          <div className="space-y-3 p-4" aria-busy="true">
            {Array.from({ length: 6 }, (_, index) => (
              <Skeleton key={index} className="h-12 rounded-lg" />
            ))}
          </div>
        }
        errorMessage={errorMessage}
        emptyMessage={emptyMessage}
      >
        <div
          aria-busy={isFetching}
          className={cn("transition-opacity", isFetching && "opacity-60")}
        >
          {children}
        </div>
      </QueryState>
      {footer}
      {pagination && onPageChange && (
        <PaginationBar
          page={pagination.page}
          totalPages={pagination.totalPages}
          onPageChange={onPageChange}
          disabled={isFetching}
        />
      )}
    </div>
  );
}
