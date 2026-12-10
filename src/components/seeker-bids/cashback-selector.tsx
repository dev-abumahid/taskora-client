import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { formatMoney } from "@/lib/format";
import type { T_cashback_quote } from "@/types/seeker";
import { useEffect } from "react";
import { useForm } from "react-hook-form";

type CashbackSelectorProps = {
  quote: T_cashback_quote | undefined;
  offerAmount: number;
  currency: string;
  applyCashback: boolean;
  chosenCashback: number;
  useMaxCashback: boolean;
  onApplyChange: (apply: boolean) => void;
  onAmountChange: (amount: number, useMax: boolean) => void;
};

type CashbackFormValues = {
  customAmount: string;
};

/** Optional cashback toggle and custom discount amount selector for checkout. */
export function CashbackSelector({
  quote,
  offerAmount,
  currency,
  applyCashback,
  chosenCashback,
  useMaxCashback,
  onApplyChange,
  onAmountChange,
}: CashbackSelectorProps) {
  const maxDiscount = quote?.effectiveMaxCashback ?? 0;
  const canApply = Boolean(quote?.eligible && maxDiscount > 0);

  const { register, setValue } = useForm<CashbackFormValues>({
    defaultValues: { customAmount: chosenCashback.toFixed(2) },
  });

  useEffect(() => {
    setValue("customAmount", chosenCashback.toFixed(2));
  }, [chosenCashback, setValue]);

  if (!canApply || !quote) return null;

  const payableAmount = Math.max(
    0,
    offerAmount - (applyCashback ? chosenCashback : 0),
  );

  return (
    <div className="flex flex-col gap-3 rounded-lg border bg-muted/40 p-3.5 text-sm">
      <div className="flex items-center justify-between gap-2">
        <div>
          <p className="font-medium text-foreground">Apply Cashback Balance</p>
          <p className="text-xs text-muted-foreground">
            Available: {formatMoney(quote.availableBalance, currency)} · Max
            allowed: {formatMoney(maxDiscount, currency)}
          </p>
        </div>
        <input
          type="checkbox"
          aria-label="Apply cashback"
          checked={applyCashback}
          onChange={(e) => onApplyChange(e.target.checked)}
          className="size-4 cursor-pointer accent-primary"
        />
      </div>

      {applyCashback && (
        <div className="flex flex-col gap-2">
          <div className="flex items-center gap-2">
            <Button
              type="button"
              size="sm"
              variant={useMaxCashback ? "default" : "outline"}
              onClick={() => onAmountChange(maxDiscount, true)}
            >
              Use Max ({formatMoney(maxDiscount, currency)})
            </Button>
            <Button
              type="button"
              size="sm"
              variant={!useMaxCashback ? "default" : "outline"}
              onClick={() => onAmountChange(chosenCashback, false)}
            >
              Custom
            </Button>
          </div>

          {!useMaxCashback && (
            <div className="flex items-center gap-2">
              <Input
                type="number"
                step="0.01"
                min={0}
                max={maxDiscount}
                aria-label="Custom cashback amount"
                {...register("customAmount", {
                  onChange: (e: React.ChangeEvent<HTMLInputElement>) => {
                    const parsed = Number.parseFloat(e.target.value);
                    if (Number.isNaN(parsed) || parsed < 0) {
                      onAmountChange(0, false);
                    } else if (parsed > maxDiscount) {
                      onAmountChange(maxDiscount, false);
                    } else {
                      onAmountChange(parsed, false);
                    }
                  },
                })}
              />
            </div>
          )}
        </div>
      )}

      <div className="flex items-center justify-between border-t pt-2 font-semibold text-foreground">
        <span>Total Payable</span>
        <span>{formatMoney(payableAmount, currency)}</span>
      </div>
    </div>
  );
}
