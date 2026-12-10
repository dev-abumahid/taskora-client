import { formatMoney } from "@/lib/format";
import { cn } from "@/lib/utils";
import { useFormContext, useWatch } from "react-hook-form";
import {
  AMOUNT_PATTERN,
  walletTypeOf,
  type WalletFormValues,
} from "./wallet-adjustment-values";

/** "Will CREDIT (+) $25.00 to Jane's available bucket (provider_rewards)". */
export function WalletSummary() {
  const { control } = useFormContext<WalletFormValues>();
  const [user, role, direction, bucket, amount] = useWatch({
    control,
    name: ["user", "role", "direction", "balanceBucket", "amount"],
  });
  const credit = direction === "credit";
  const value =
    AMOUNT_PATTERN.test(amount.trim()) && Number(amount) > 0
      ? Number(amount)
      : 0;

  return (
    <p
      aria-live="polite"
      className={cn(
        "rounded-lg border p-3 text-sm text-foreground",
        credit
          ? "border-success/30 bg-success/10"
          : "border-destructive/30 bg-destructive/10",
      )}
    >
      Will{" "}
      <strong className={credit ? "text-success" : "text-destructive"}>
        {credit ? "CREDIT (+)" : "DEBIT (-)"} {formatMoney(value, "AUD")}
      </strong>{" "}
      to <strong>{user ? `${user.name}'s` : "Selected User's"}</strong> {bucket}{" "}
      bucket{" "}
      <span className="font-mono text-xs text-muted-foreground">
        ({walletTypeOf(role)})
      </span>
    </p>
  );
}
