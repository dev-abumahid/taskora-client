import { CashbackSelector } from "@/components/seeker-bids/cashback-selector";
import { redirectToStripeCheckout } from "@/components/seeker-bids/bid-helpers";
import { Button } from "@/components/ui/button";
import { getApiErrorMessage } from "@/lib/api-error";
import { formatMoney } from "@/lib/format";
import {
  useCreatePaymentCheckoutMutation,
  useGetCashbackQuoteQuery,
} from "@/redux/apis/seeker.api";
import { useState } from "react";

type CashbackChoice = { apply: boolean; amount: number; useMax: boolean };

type PaymentCheckoutStepProps = {
  jobId: string;
  /** The offer, or a long-term job's contract deposit. */
  amount: number;
  currency: string;
  isLongTerm: boolean;
  onCancel: () => void;
};

/**
 * Amount due, optional reward cashback (single tasks only) and the button
 * that opens Stripe Checkout (MakePaymentDialog in Flutter).
 */
export function PaymentCheckoutStep({
  jobId,
  amount,
  currency,
  isLongTerm,
  onCancel,
}: PaymentCheckoutStepProps) {
  const { data: quoteResponse } = useGetCashbackQuoteQuery(jobId, {
    skip: isLongTerm,
  });
  const quote = isLongTerm ? undefined : quoteResponse?.data;
  const maxCashback = quote?.eligible ? quote.effectiveMaxCashback : 0;

  const [picked, setPicked] = useState<CashbackChoice | null>(null);
  // Until the seeker changes it, use as much cashback as allowed.
  const cashback: CashbackChoice = picked ?? {
    apply: maxCashback > 0,
    amount: maxCashback,
    useMax: true,
  };
  const discount = cashback.apply ? cashback.amount : 0;

  const [createCheckout, { isLoading }] = useCreatePaymentCheckoutMutation();
  const [error, setError] = useState<string | null>(null);

  const pay = async () => {
    setError(null);
    try {
      const response = await createCheckout({
        jobId,
        applyCashback: discount > 0 ? discount : undefined,
        useMaxCashback: cashback.useMax,
      }).unwrap();
      if (!response.data?.url) {
        setError("Something went wrong while generating checkout session.");
        return;
      }
      redirectToStripeCheckout({
        checkoutUrl: response.data.url,
        jobId,
        jobType: isLongTerm ? "contract" : "single_task",
      });
    } catch (err) {
      setError(
        getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "Payment initialization failed.",
        ),
      );
    }
  };

  return (
    <div className="flex flex-col gap-4">
      <div className="flex items-center justify-between gap-2 rounded-lg border p-3 text-sm">
        <span className="text-muted-foreground">
          {isLongTerm ? "Deposit Amount" : "Amount"}
        </span>
        <span className="text-base font-semibold text-foreground">
          {formatMoney(amount, currency)}
        </span>
      </div>

      <CashbackSelector
        quote={quote}
        offerAmount={amount}
        currency={currency}
        applyCashback={cashback.apply}
        chosenCashback={cashback.amount}
        useMaxCashback={cashback.useMax}
        onApplyChange={(apply) => setPicked({ ...cashback, apply })}
        onAmountChange={(value, useMax) =>
          setPicked({ apply: true, amount: value, useMax })
        }
      />

      {error && (
        <p role="alert" className="text-sm text-destructive">
          {error}
        </p>
      )}

      <div className="flex flex-col-reverse gap-2 sm:flex-row sm:justify-end">
        <Button
          type="button"
          variant="outline"
          disabled={isLoading}
          onClick={onCancel}
        >
          Cancel
        </Button>
        <Button type="button" disabled={isLoading} onClick={() => void pay()}>
          {isLoading
            ? "Redirecting..."
            : `Pay ${formatMoney(Math.max(0, amount - discount), currency)}`}
        </Button>
      </div>
    </div>
  );
}
