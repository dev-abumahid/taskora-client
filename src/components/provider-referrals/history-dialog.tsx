import { QueryState } from "@/components/shared/query-state";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import type { ReactNode } from "react";
import { ListSkeleton } from "./list-skeleton";
import { PaginationBar } from "./pagination-bar";

type HistoryDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  description: string;
  children: ReactNode;
};

/** Full list in a dialog; its content unmounts on close, resetting filters. */
export function HistoryDialog({
  open,
  onOpenChange,
  title,
  description,
  children,
}: HistoryDialogProps) {
  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="flex max-h-[90svh] flex-col gap-0 p-0 sm:max-w-3xl">
        <DialogHeader className="border-b p-4 pr-12 sm:p-5 sm:pr-12">
          <DialogTitle>{title}</DialogTitle>
          <DialogDescription>{description}</DialogDescription>
        </DialogHeader>
        {children}
      </DialogContent>
    </Dialog>
  );
}

type HistoryDialogBodyProps = {
  filters: ReactNode;
  isLoading: boolean;
  isFetching: boolean;
  isError: boolean;
  isEmpty: boolean;
  onRetry: () => void;
  errorMessage: string;
  emptyMessage: string;
  page: number;
  totalPages: number;
  onPageChange: (page: number) => void;
  children: ReactNode;
};

/** Filters, the scrolling list and the pager. */
export function HistoryDialogBody({
  filters,
  isLoading,
  isFetching,
  isError,
  isEmpty,
  onRetry,
  errorMessage,
  emptyMessage,
  page,
  totalPages,
  onPageChange,
  children,
}: HistoryDialogBodyProps) {
  return (
    <>
      <div className="flex flex-col gap-2 border-b p-4 sm:flex-row sm:flex-wrap sm:items-center sm:px-5">
        {filters}
      </div>
      <div className="min-h-0 flex-1 overflow-y-auto">
        <QueryState
          isLoading={isLoading}
          isError={isError}
          isEmpty={isEmpty}
          onRetry={onRetry}
          loading={<ListSkeleton rows={5} />}
          errorMessage={errorMessage}
          emptyMessage={emptyMessage}
        >
          <ul
            aria-busy={isFetching}
            className="divide-y transition-opacity aria-busy:opacity-60"
          >
            {children}
          </ul>
        </QueryState>
      </div>
      <PaginationBar
        page={page}
        totalPages={totalPages}
        onPageChange={onPageChange}
        disabled={isFetching}
      />
    </>
  );
}
