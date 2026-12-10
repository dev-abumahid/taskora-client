import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { getApiErrorMessage } from "@/lib/api-error";
import { useRequestWithdrawalMutation } from "@/redux/apis/wallet.api";
import type { T_wallet_summary } from "@/types/wallet";
import { ArrowUp, CircleAlert, LoaderCircle } from "lucide-react";
import { useForm } from "react-hook-form";

type WithdrawFormValues = {
  amount: string;
};

type WithdrawFundsModalProps = {
  wallet: T_wallet_summary;
  open: boolean;
  onOpenChange: (open: boolean) => void;
  onSuccess: (message: string) => void;
};

/** Modal form to submit a provider wallet withdrawal request. */
export function WithdrawFundsModal({
  wallet,
  open,
  onOpenChange,
  onSuccess,
}: WithdrawFundsModalProps) {
  const [requestWithdrawal, { isLoading }] = useRequestWithdrawalMutation();
  const {
    register,
    handleSubmit,
    setValue,
    setError,
    reset,
    formState: { errors },
  } = useForm<WithdrawFormValues>({
    defaultValues: { amount: "" },
  });

  const handleClose = (nextOpen: boolean) => {
    if (!nextOpen) {
      reset({ amount: "" });
    }
    onOpenChange(nextOpen);
  };

  const handleMax = () => {
    setValue("amount", wallet.availableBalance.toFixed(2), {
      shouldValidate: true,
    });
  };

  const onSubmit = async ({ amount }: WithdrawFormValues) => {
    if (!wallet.withdrawalEnabled) {
      setError("root", {
        message: "Withdrawals are currently disabled by the administration.",
      });
      return;
    }

    const parsed = Number.parseFloat(amount.trim());
    try {
      const message = await requestWithdrawal({ amount: parsed }).unwrap();
      reset({ amount: "" });
      onOpenChange(false);
      onSuccess(message);
    } catch (error) {
      setError("root", {
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to submit withdrawal request.",
        ),
      });
    }
  };

  const errorMessage = errors.root?.message ?? errors.amount?.message;

  return (
    <Dialog open={open} onOpenChange={handleClose}>
      <DialogContent className="sm:max-w-[480px]">
        <DialogHeader>
          <div className="flex items-center gap-2.5">
            <div className="rounded-lg bg-accent p-2 text-primary">
              <ArrowUp className="size-5" aria-hidden />
            </div>
            <DialogTitle className="text-lg font-bold">
              Withdraw Rewards
            </DialogTitle>
          </div>
        </DialogHeader>

        <form
          noValidate
          onSubmit={handleSubmit(onSubmit)}
          className="flex flex-col gap-4"
        >
          <div className="flex items-center justify-between rounded-lg border bg-muted/50 px-4 py-3">
            <span className="text-sm text-muted-foreground">
              Available for Withdrawal:
            </span>
            <span className="text-base font-bold text-primary">
              ${wallet.availableBalance.toFixed(2)} {wallet.currency}
            </span>
          </div>

          <div className="flex flex-col gap-1.5">
            <label
              htmlFor="withdraw-amount"
              className="text-sm font-semibold text-foreground"
            >
              Withdrawal Amount
            </label>
            <div className="flex items-center gap-2">
              <div className="relative flex-1">
                <span className="pointer-events-none absolute top-1/2 left-3 -translate-y-1/2 text-sm font-bold text-foreground">
                  $
                </span>
                <Input
                  id="withdraw-amount"
                  type="number"
                  step="0.01"
                  min={0}
                  inputMode="decimal"
                  placeholder="Enter amount (e.g. 50)"
                  disabled={isLoading}
                  aria-invalid={!!errors.amount}
                  className="pl-7"
                  {...register("amount", {
                    validate: (value) => {
                      const num = Number.parseFloat(value.trim());
                      if (Number.isNaN(num) || num <= 0) {
                        return "Please enter a valid amount.";
                      }
                      if (num < wallet.minimumWithdrawalAmount) {
                        return `Minimum withdrawal is $${wallet.minimumWithdrawalAmount.toFixed(2)} ${wallet.currency}.`;
                      }
                      if (num > wallet.availableBalance) {
                        return `Amount exceeds available balance of $${wallet.availableBalance.toFixed(2)} ${wallet.currency}.`;
                      }
                      return true;
                    },
                  })}
                />
              </div>
              <Button
                type="button"
                variant="secondary"
                disabled={isLoading}
                onClick={handleMax}
                className="bg-accent font-bold text-primary hover:bg-accent/80"
              >
                Max
              </Button>
            </div>
            <p className="text-xs text-muted-foreground">
              Min. withdrawal is ${wallet.minimumWithdrawalAmount.toFixed(2)}{" "}
              {wallet.currency}.
            </p>
          </div>

          {errorMessage && (
            <div
              role="alert"
              className="flex items-start gap-2 rounded-lg border border-destructive/40 bg-destructive/10 p-3 text-xs font-medium text-destructive"
            >
              <CircleAlert className="mt-0.5 size-4 shrink-0" aria-hidden />
              <span>{errorMessage}</span>
            </div>
          )}

          <div className="flex flex-col-reverse gap-3 pt-2 sm:flex-row">
            <Button
              type="button"
              variant="outline"
              disabled={isLoading}
              onClick={() => handleClose(false)}
              className="h-11 flex-1"
            >
              Cancel
            </Button>
            <Button type="submit" disabled={isLoading} className="h-11 flex-1">
              {isLoading && (
                <LoaderCircle className="size-4 animate-spin" aria-hidden />
              )}
              Withdraw Now
            </Button>
          </div>
        </form>
      </DialogContent>
    </Dialog>
  );
}
