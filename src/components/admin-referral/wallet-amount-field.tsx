import { Input } from "@/components/ui/input";
import { formatMoney } from "@/lib/format";
import { cn } from "@/lib/utils";
import { useId } from "react";
import { useFormContext, useWatch } from "react-hook-form";
import {
  AMOUNT_PATTERN,
  QUICK_AMOUNTS,
  type WalletFormValues,
} from "./wallet-adjustment-values";

/** Dollar amount in AUD with quick-pick chips. */
export function WalletAmountField() {
  const id = useId();
  const {
    control,
    register,
    setValue,
    formState: { errors },
  } = useFormContext<WalletFormValues>();
  const amount = useWatch({ control, name: "amount" });

  return (
    <div className="space-y-2">
      <div className="relative">
        <span
          className="pointer-events-none absolute top-1/2 left-3 -translate-y-1/2 text-sm font-semibold text-muted-foreground"
          aria-hidden
        >
          $
        </span>
        <Input
          id={id}
          inputMode="decimal"
          placeholder="0.00"
          aria-label="Adjustment amount in AUD"
          aria-invalid={Boolean(errors.amount)}
          className="pr-14 pl-7 text-base font-semibold"
          {...register("amount", {
            required: "Adjustment amount is required",
            validate: (value) =>
              (AMOUNT_PATTERN.test(value.trim()) && Number(value) > 0) ||
              "Enter a valid amount greater than 0",
          })}
        />
        <span className="pointer-events-none absolute top-1/2 right-3 -translate-y-1/2 text-xs font-semibold text-muted-foreground">
          AUD
        </span>
      </div>
      {errors.amount && (
        <p role="alert" className="text-xs text-destructive">
          {errors.amount.message}
        </p>
      )}
      <div className="flex flex-wrap gap-2">
        {QUICK_AMOUNTS.map((value) => {
          const text = value.toFixed(2);
          const active = amount === text;
          return (
            <button
              key={value}
              type="button"
              aria-pressed={active}
              onClick={() =>
                setValue("amount", text, {
                  shouldValidate: true,
                  shouldDirty: true,
                })
              }
              className={cn(
                "rounded-md border px-2.5 py-1 text-xs font-semibold transition-colors focus-visible:ring-3 focus-visible:ring-ring/50 focus-visible:outline-none",
                active
                  ? "border-primary/40 bg-primary/10 text-primary"
                  : "bg-muted text-muted-foreground hover:text-foreground",
              )}
            >
              +{formatMoney(value, "AUD")}
            </button>
          );
        })}
      </div>
    </div>
  );
}
