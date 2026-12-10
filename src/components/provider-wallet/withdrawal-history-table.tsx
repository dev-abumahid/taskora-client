import { QueryState } from "@/components/shared/query-state";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import type { T_paged, T_wallet_withdrawal } from "@/types/wallet";
import { cn } from "cn";
import { Check, ChevronLeft, ChevronRight, Copy } from "lucide-react";
import { useState } from "react";

const COLUMNS = ["DATE & TIME", "AMOUNT", "STATUS", "TRANSFER ID", "ID"];

function formatWithdrawalDate(iso: string) {
  if (!iso) return "N/A";
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return iso;
  return new Intl.DateTimeFormat("en-AU", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  }).format(date);
}

function statusMeta(status: string) {
  const normalized = status.toLowerCase();
  if (["paid", "completed", "succeeded"].includes(normalized)) {
    return {
      label: "Paid",
      className: "bg-success/15 text-success",
    };
  }
  if (["pending", "processing"].includes(normalized)) {
    return {
      label: "Pending",
      className: "bg-warning/15 text-warning",
    };
  }
  if (["failed", "rejected"].includes(normalized)) {
    return {
      label: "Failed",
      className: "bg-destructive/15 text-destructive",
    };
  }
  return {
    label: status ? status[0].toUpperCase() + status.slice(1) : "Unknown",
    className: "bg-muted text-muted-foreground",
  };
}

function CopyButton({ value, label }: { value: string; label: string }) {
  const [copied, setCopied] = useState(false);

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(value);
      setCopied(true);
      window.setTimeout(() => setCopied(false), 1200);
    } catch {
      // Clipboard may be unavailable in non-secure contexts.
    }
  };

  return (
    <Button
      type="button"
      variant="ghost"
      size="icon-xs"
      onClick={() => void handleCopy()}
      aria-label={label}
      title={copied ? "Copied!" : label}
      className="text-muted-foreground hover:text-foreground"
    >
      {copied ? (
        <Check className="size-3.5 text-success" aria-hidden />
      ) : (
        <Copy className="size-3.5" aria-hidden />
      )}
    </Button>
  );
}

type WithdrawalHistoryTableProps = {
  data?: T_paged<T_wallet_withdrawal>;
  isLoading: boolean;
  isError: boolean;
  onRetry: () => void;
  page: number;
  onPageChange: (page: number) => void;
};

/** Paginated table of the provider's withdrawal requests. */
export function WithdrawalHistoryTable({
  data,
  isLoading,
  isError,
  onRetry,
  page,
  onPageChange,
}: WithdrawalHistoryTableProps) {
  const items = data?.items ?? [];
  const total = data?.total ?? 0;
  const totalPages = data?.totalPages ?? 1;

  return (
    <section className="overflow-hidden rounded-xl border bg-card shadow-xs">
      <div className="border-b px-6 py-5">
        <h2 className="text-lg font-bold text-foreground">
          Withdrawal History
        </h2>
        {!isLoading && !isError && (
          <p className="mt-1 text-sm text-muted-foreground">
            Total {total} withdrawal requests
          </p>
        )}
      </div>

      <QueryState
        isLoading={isLoading}
        isError={isError}
        isEmpty={items.length === 0}
        onRetry={onRetry}
        loading={
          <div className="flex flex-col gap-2 p-6" aria-busy="true">
            {Array.from({ length: 5 }, (_, index) => (
              <Skeleton key={index} className="h-12 rounded-lg" />
            ))}
          </div>
        }
        errorMessage="Failed to load withdrawal history."
        emptyMessage="No withdrawal records found."
      >
        <Table className="min-w-210">
          <TableHeader>
            <TableRow className="bg-muted/50 hover:bg-muted/50">
              {COLUMNS.map((column) => (
                <TableHead
                  key={column}
                  className="px-6 py-3.5 text-xs font-bold tracking-wider text-muted-foreground"
                >
                  {column}
                </TableHead>
              ))}
            </TableRow>
          </TableHeader>
          <TableBody>
            {items.map((item) => {
              const badge = statusMeta(item.status);
              const shortId =
                item.id.length > 8 ? `${item.id.slice(0, 8)}...` : item.id;

              return (
                <TableRow key={item.id}>
                  <TableCell className="px-6 py-4 text-sm text-foreground">
                    {formatWithdrawalDate(item.createdAt)}
                  </TableCell>
                  <TableCell className="px-6 py-4 text-sm font-bold text-foreground">
                    ${item.amount.toFixed(2)} {item.currency}
                  </TableCell>
                  <TableCell className="px-6 py-4">
                    <span
                      className={cn(
                        "inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-semibold",
                        badge.className,
                      )}
                    >
                      {badge.label}
                    </span>
                  </TableCell>
                  <TableCell className="px-6 py-4">
                    <div className="flex items-center gap-1.5">
                      <span className="max-w-52 truncate font-mono text-sm text-muted-foreground">
                        {item.stripeTransferId || "—"}
                      </span>
                      {item.stripeTransferId && (
                        <CopyButton
                          value={item.stripeTransferId}
                          label="Copy Transfer ID"
                        />
                      )}
                    </div>
                  </TableCell>
                  <TableCell className="px-6 py-4">
                    <div className="flex items-center gap-1.5">
                      <span className="font-mono text-xs text-muted-foreground">
                        {shortId}
                      </span>
                      {item.id && (
                        <CopyButton value={item.id} label="Copy ID" />
                      )}
                    </div>
                  </TableCell>
                </TableRow>
              );
            })}
          </TableBody>
        </Table>

        {total > 0 && (
          <div className="flex flex-col items-center justify-between gap-3 border-t px-6 py-4 sm:flex-row">
            <p className="text-sm text-muted-foreground">
              Showing {items.length} of {total} records (Page {page} of{" "}
              {totalPages})
            </p>
            <div className="flex items-center gap-2">
              <Button
                type="button"
                variant="outline"
                size="sm"
                disabled={page <= 1}
                onClick={() => onPageChange(page - 1)}
              >
                <ChevronLeft className="size-4" aria-hidden />
                Previous
              </Button>
              <Button
                type="button"
                variant="outline"
                size="sm"
                disabled={page >= totalPages}
                onClick={() => onPageChange(page + 1)}
              >
                Next
                <ChevronRight className="size-4" aria-hidden />
              </Button>
            </div>
          </div>
        )}
      </QueryState>
    </section>
  );
}
