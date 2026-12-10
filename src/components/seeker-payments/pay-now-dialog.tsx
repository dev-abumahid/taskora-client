import { AcceptOfferContractStep } from "@/components/seeker-bids/accept-offer-contract-step";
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
import { useLazyGetJobContractQuery } from "@/redux/apis/seeker.api";
import type { T_payment_service } from "@/types/seeker";
import { useState } from "react";
import { InfoRows } from "./info-rows";
import { PaymentCheckoutStep } from "./payment-checkout-step";
import { PAYMENT_ACTION_CLASS } from "./payment-tabs";

type PayNowDialogProps = {
  service: T_payment_service;
};

type Step = { kind: "contract" } | { kind: "payment"; amount: number };

/**
 * "Pay Now" for a due service. A long-term job without a contract fills in
 * the contract form first and pays its deposit; one with a contract pays
 * the deposit saved on it; a single task pays the accepted offer.
 */
export function PayNowDialog({ service }: PayNowDialogProps) {
  const [step, setStep] = useState<Step | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [getContract, { isFetching }] = useLazyGetJobContractQuery();

  const offer = service.acceptedOfferPrice ?? 0;
  const currency = service.currency || "AUD";
  const isLongTerm = Boolean(service.isLongTerm);
  const providerName = service.selectedProviderInfo?.businessName || "Unknown";

  const start = async () => {
    setError(null);
    if (!isLongTerm) {
      setStep({ kind: "payment", amount: offer });
      return;
    }
    if (!service.hasContract) {
      setStep({ kind: "contract" });
      return;
    }
    try {
      const response = await getContract(service.id).unwrap();
      const deposit = response.data?.depositAmount ?? 0;
      setStep({ kind: "payment", amount: deposit > 0 ? deposit : offer });
    } catch (err) {
      setError(
        getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "Failed to load the contract.",
        ),
      );
    }
  };

  const close = () => setStep(null);

  return (
    <div className="relative z-10 flex flex-col gap-1 lg:items-end">
      <Button
        type="button"
        className={PAYMENT_ACTION_CLASS}
        disabled={isFetching}
        onClick={() => void start()}
      >
        {isFetching ? "Loading..." : "Pay Now"}
      </Button>
      {error && (
        <p role="alert" className="text-xs text-destructive">
          {error}
        </p>
      )}

      <Dialog open={step !== null} onOpenChange={(open) => !open && close()}>
        <DialogContent className="max-h-[90vh] overflow-y-auto sm:max-w-lg">
          <DialogHeader>
            <DialogTitle>
              {step?.kind === "contract" ? "Contract Form" : "Make Payment"}
            </DialogTitle>
            <DialogDescription>
              {step?.kind === "contract"
                ? "Set the contract terms before paying the deposit."
                : `Pay ${providerName} for this service.`}
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-3 rounded-lg border p-3">
            <p className="font-semibold text-primary">{service.title}</p>
            <InfoRows
              rows={[
                { label: "Provider", value: providerName },
                { label: "Location", value: service.locationText || "N/A" },
                { label: "Duration", value: service.duration || "N/A" },
                {
                  label: "Category",
                  value: service.category?.name || "General",
                },
                { label: "Offer", value: formatMoney(offer, currency) },
              ]}
            />
          </div>

          {step?.kind === "contract" && (
            <AcceptOfferContractStep
              jobId={service.id}
              offerPrice={offer}
              serviceDuration={service.duration}
              onBack={close}
              backLabel="Cancel"
              onSuccess={(deposit) =>
                setStep({ kind: "payment", amount: deposit || offer })
              }
            />
          )}

          {step?.kind === "payment" && (
            <PaymentCheckoutStep
              jobId={service.id}
              amount={step.amount}
              currency={currency}
              isLongTerm={isLongTerm}
              onCancel={close}
            />
          )}
        </DialogContent>
      </Dialog>
    </div>
  );
}
