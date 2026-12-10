import { StarRating } from "@/components/shared/star-rating";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { getApiErrorMessage } from "@/lib/api-error";
import { formatMoney } from "@/lib/format";
import {
  useCreatePaymentCheckoutMutation,
  useGetCashbackQuoteQuery,
} from "@/redux/apis/seeker.api";
import type { T_job_bid } from "@/types/seeker";
import { useEffect, useState } from "react";
import { AcceptOfferContractStep } from "./accept-offer-contract-step";
import {
  getProviderInitials,
  getProviderName,
  redirectToStripeCheckout,
} from "./bid-helpers";
import { CashbackSelector } from "./cashback-selector";

type AcceptOfferDialogProps = {
  bid: T_job_bid | null;
  open: boolean;
  onOpenChange: (open: boolean) => void;
  onAccepted: () => void;
};

type DialogStep = "overview" | "contract" | "payment";

/** Multi-step Accept Offer modal (overview -> contract for long-term -> payment). */
export function AcceptOfferDialog({
  bid,
  open,
  onOpenChange,
  onAccepted,
}: AcceptOfferDialogProps) {
  const [step, setStep] = useState<DialogStep>("overview");
  const [depositAmount, setDepositAmount] = useState<number>(0);
  const [applyCashback, setApplyCashback] = useState(false);
  const [chosenCashback, setChosenCashback] = useState(0);
  const [useMaxCashback, setUseMaxCashback] = useState(true);
  const [checkoutError, setCheckoutError] = useState<string | null>(null);

  const jobId = bid?.job.id ?? "";
  const isLongTerm = Boolean(bid?.job.isLongTerm);
  const currency = bid?.currency ?? "AUD";

  const { data: cashbackResponse } = useGetCashbackQuoteQuery(jobId, {
    skip: !open || !jobId,
  });
  const quote = cashbackResponse?.data;

  const [createCheckout, { isLoading: isPaying }] =
    useCreatePaymentCheckoutMutation();

  useEffect(() => {
    if (!open) {
      setStep("overview");
      setCheckoutError(null);
      return;
    }
    if (quote?.eligible && quote.effectiveMaxCashback > 0) {
      setApplyCashback(true);
      setChosenCashback(quote.effectiveMaxCashback);
      setUseMaxCashback(true);
    } else {
      setApplyCashback(false);
      setChosenCashback(0);
    }
  }, [open, quote]);

  if (!bid) return null;

  const providerName = getProviderName(bid.provider);
  const rating = bid.provider.avgRating ?? 0;

  const handleCheckout = async (jobType: "single_task" | "contract") => {
    setCheckoutError(null);
    try {
      const response = await createCheckout({
        jobId: bid.job.id,
        applyCashback: applyCashback ? chosenCashback : undefined,
        useMaxCashback,
      }).unwrap();

      if (response.data?.url) {
        onOpenChange(false);
        redirectToStripeCheckout({
          checkoutUrl: response.data.url,
          jobId: bid.job.id,
          jobType,
        });
      } else {
        setCheckoutError("Failed to initialize payment gateway.");
      }
    } catch (err) {
      setCheckoutError(
        getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "Payment initialization failed.",
        ),
      );
    }
  };

  const titleByStep: Record<DialogStep, string> = {
    overview: isLongTerm ? "Accept Contract Offer" : "Accept Offer",
    contract: "Contract Details",
    payment: "Make Payment",
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="max-h-[90vh] overflow-y-auto sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>{titleByStep[step]}</DialogTitle>
          <DialogDescription>
            Review the offer details with {providerName}.
          </DialogDescription>
        </DialogHeader>

        <div className="flex items-center gap-3 rounded-lg border bg-muted/30 p-3">
          <Avatar className="size-12">
            <AvatarImage
              src={bid.provider.avatarUrl ?? undefined}
              alt={providerName}
            />
            <AvatarFallback>{getProviderInitials(providerName)}</AvatarFallback>
          </Avatar>
          <div className="min-w-0 flex-1">
            <p className="truncate font-semibold text-foreground">
              {providerName}
            </p>
            <p className="truncate text-xs text-muted-foreground">
              {bid.provider.email ?? "No email provided"}
            </p>
            <div className="mt-1 flex items-center gap-1.5">
              <span className="rounded bg-primary px-1.5 py-0.5 text-[11px] font-medium text-primary-foreground">
                {rating.toFixed(1)}
              </span>
              <StarRating rating={rating} />
            </div>
          </div>
        </div>

        <div className="grid grid-cols-1 gap-2 rounded-lg border p-3 text-sm sm:grid-cols-2">
          <div className="sm:col-span-2">
            <p className="font-semibold text-primary">{bid.job.title}</p>
          </div>
          <div>
            <span className="text-muted-foreground">Location: </span>
            <span className="font-medium text-foreground">
              {bid.job.location || "N/A"}
            </span>
          </div>
          <div>
            <span className="text-muted-foreground">Duration: </span>
            <span className="font-medium text-foreground">
              {bid.job.serviceDuration || "N/A"}
            </span>
          </div>
          <div>
            <span className="text-muted-foreground">Category: </span>
            <span className="font-medium text-foreground">
              {bid.job.category || "N/A"}
            </span>
          </div>
          <div>
            <span className="text-muted-foreground">Offer: </span>
            <span className="font-semibold text-foreground">
              {formatMoney(bid.offerPrice, currency)}
            </span>
          </div>
        </div>

        {step === "overview" && (
          <div className="flex flex-col gap-4">
            {!isLongTerm && (
              <CashbackSelector
                quote={quote}
                offerAmount={bid.offerPrice}
                currency={currency}
                applyCashback={applyCashback}
                chosenCashback={chosenCashback}
                useMaxCashback={useMaxCashback}
                onApplyChange={setApplyCashback}
                onAmountChange={(amount, useMax) => {
                  setChosenCashback(amount);
                  setUseMaxCashback(useMax);
                }}
              />
            )}

            {checkoutError && (
              <p role="alert" className="text-sm text-destructive">
                {checkoutError}
              </p>
            )}

            <div className="flex flex-col-reverse gap-2 sm:flex-row sm:justify-end">
              <Button
                type="button"
                variant="outline"
                disabled={isPaying}
                onClick={() => {
                  onOpenChange(false);
                  onAccepted();
                }}
              >
                Pay Later
              </Button>
              <Button
                type="button"
                disabled={isPaying}
                onClick={() => {
                  if (isLongTerm) {
                    setStep("contract");
                  } else {
                    void handleCheckout("single_task");
                  }
                }}
              >
                {isPaying
                  ? "Processing..."
                  : isLongTerm
                    ? "Continue to Contract"
                    : "Pay Now"}
              </Button>
            </div>
          </div>
        )}

        {step === "contract" && (
          <AcceptOfferContractStep
            jobId={bid.job.id}
            bidId={bid.id}
            offerPrice={bid.offerPrice}
            serviceDuration={bid.job.serviceDuration}
            onBack={() => setStep("overview")}
            onSuccess={(amount) => {
              setDepositAmount(amount);
              setStep("payment");
            }}
          />
        )}

        {step === "payment" && (
          <div className="flex flex-col gap-4">
            <div className="flex items-center justify-between rounded-lg border p-3 text-sm">
              <span className="text-muted-foreground">Deposit Amount</span>
              <span className="text-base font-semibold text-foreground">
                {formatMoney(depositAmount || bid.offerPrice, currency)}
              </span>
            </div>

            <CashbackSelector
              quote={quote}
              offerAmount={depositAmount || bid.offerPrice}
              currency={currency}
              applyCashback={applyCashback}
              chosenCashback={chosenCashback}
              useMaxCashback={useMaxCashback}
              onApplyChange={setApplyCashback}
              onAmountChange={(amount, useMax) => {
                setChosenCashback(amount);
                setUseMaxCashback(useMax);
              }}
            />

            {checkoutError && (
              <p role="alert" className="text-sm text-destructive">
                {checkoutError}
              </p>
            )}

            <div className="flex justify-end gap-2">
              <Button
                type="button"
                variant="outline"
                disabled={isPaying}
                onClick={() => {
                  onOpenChange(false);
                  onAccepted();
                }}
              >
                Pay Later
              </Button>
              <Button
                type="button"
                disabled={isPaying}
                onClick={() => void handleCheckout("contract")}
              >
                {isPaying ? "Redirecting..." : "Proceed to Payment"}
              </Button>
            </div>
          </div>
        )}
      </DialogContent>
    </Dialog>
  );
}
