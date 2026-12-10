import type { T_wallet_transaction } from "@/types/wallet";
import { cn } from "cn";
import { ArrowDown, ArrowUp, Lock } from "lucide-react";
import { TonePill } from "./tone-pill";
import {
  TONES,
  cleanDescription,
  formatDayMonthYearTime,
  isCredit,
  isReserved,
  transactionStatus,
  transactionStatusTone,
  transactionTitle,
  signedDollars,
} from "./wallet-format";

/** One ledger entry: credit (down arrow), debit (up) or reserved (lock). */
export function TransactionItem({ tx }: { tx: T_wallet_transaction }) {
  const reserved = isReserved(tx);
  const credit = isCredit(tx);
  const [Icon, tone] = reserved
    ? [Lock, "gold" as const]
    : credit
      ? [ArrowDown, "success" as const]
      : [ArrowUp, "danger" as const];
  const status = transactionStatus(tx);
  const description = cleanDescription(tx.description, tx.relatedIds);

  return (
    <li className="flex items-start gap-3 px-4 py-3.5">
      <span
        aria-hidden
        className={cn(
          "flex size-10 shrink-0 items-center justify-center rounded-full",
          TONES[tone],
        )}
      >
        <Icon className="size-5" />
      </span>
      <div className="flex min-w-0 flex-1 flex-col gap-1">
        <p className="truncate text-sm font-semibold text-foreground">
          {transactionTitle(tx)}
        </p>
        {description && (
          <p className="line-clamp-2 text-xs text-muted-foreground">
            {description}
          </p>
        )}
        <p className="text-xs text-muted-foreground">
          {formatDayMonthYearTime(tx.createdAt)}
        </p>
      </div>
      <div className="flex shrink-0 flex-col items-end gap-1.5">
        <p
          className={cn(
            "text-sm font-bold tabular-nums",
            reserved
              ? "text-warning"
              : credit
                ? "text-success"
                : "text-destructive",
          )}
        >
          {signedDollars(tx.amount, reserved ? "" : credit ? "+" : "-")}
        </p>
        <TonePill tone={transactionStatusTone(status)} label={status} />
      </div>
    </li>
  );
}
