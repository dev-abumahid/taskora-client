import { Button } from "@/components/ui/button";
import { ChevronRight, CircleAlert, ReceiptText, RotateCw } from "lucide-react";
import type { ReactNode } from "react";
import { Link } from "react-router";
import { ListSkeleton } from "./list-skeleton";

type HistoryCardProps = {
  title: string;
  /** Total records on the server, for "View all N records". */
  total: number;
  shown: number;
  /** Opens the full list: a dialog callback or a page link. */
  viewAll: { onClick: () => void } | { to: string };
  isLoading: boolean;
  isError: boolean;
  onRetry: () => void;
  errorMessage: string;
  emptyTitle: string;
  emptyMessage: string;
  totalNoun?: string;
  children: ReactNode;
};

/** "View all" as a button or a link, styled the same. */
function ViewAll({
  viewAll,
  className,
  children,
}: {
  viewAll: HistoryCardProps["viewAll"];
  className?: string;
  children: ReactNode;
}) {
  if ("to" in viewAll)
    return (
      <Button asChild variant="link" size="sm" className={className}>
        <Link to={viewAll.to}>{children}</Link>
      </Button>
    );
  return (
    <Button
      variant="link"
      size="sm"
      className={className}
      onClick={viewAll.onClick}
    >
      {children}
    </Button>
  );
}

/** A card with the latest few records and a way to see them all. */
export function HistoryCard({
  title,
  total,
  shown,
  viewAll,
  isLoading,
  isError,
  onRetry,
  errorMessage,
  emptyTitle,
  emptyMessage,
  totalNoun = "records",
  children,
}: HistoryCardProps) {
  let body: ReactNode;
  if (isLoading) body = <ListSkeleton />;
  else if (isError)
    body = (
      <div
        role="alert"
        className="flex flex-col items-center gap-2 p-8 text-center"
      >
        <CircleAlert className="size-8 text-destructive" aria-hidden />
        <p className="text-xs text-muted-foreground">{errorMessage}</p>
        <Button variant="outline" size="sm" onClick={onRetry}>
          <RotateCw data-icon="inline-start" />
          Try Again
        </Button>
      </div>
    );
  else if (shown === 0)
    body = (
      <div role="status" className="flex flex-col items-center p-8 text-center">
        <span className="rounded-full bg-background p-4" aria-hidden>
          <ReceiptText className="size-7 text-muted-foreground/60" />
        </span>
        <p className="mt-4 text-sm font-semibold text-foreground">
          {emptyTitle}
        </p>
        <p className="mt-1 text-xs text-muted-foreground">{emptyMessage}</p>
      </div>
    );
  else
    body = (
      <>
        <ul className="divide-y">{children}</ul>
        {total > shown && (
          <div className="flex justify-center border-t p-2">
            <ViewAll viewAll={viewAll} className="text-xs font-semibold">
              View all {total} {totalNoun}
              <ChevronRight data-icon="inline-end" />
            </ViewAll>
          </div>
        )}
      </>
    );

  return (
    <section className="overflow-hidden rounded-xl border bg-card shadow-xs">
      <header className="flex items-center justify-between gap-3 border-b px-4 py-2 sm:px-5">
        <h2 className="font-sans text-base font-bold text-foreground sm:text-lg">
          {title}
        </h2>
        <ViewAll viewAll={viewAll} className="px-0">
          View all
        </ViewAll>
      </header>
      {body}
    </section>
  );
}
