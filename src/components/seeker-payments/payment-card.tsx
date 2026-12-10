import { JobSummary } from "@/components/provider-jobs/job-summary";
import { RequestProviderSection } from "@/components/seeker-requests/request-provider-section";
import { Button } from "@/components/ui/button";
import type { T_payment_service } from "@/types/seeker";
import { PayNowDialog } from "./pay-now-dialog";
import { PAYMENT_ACTION_CLASS } from "./payment-tabs";
import { RefundDetailsDialog } from "./refund-details-dialog";

type PaymentCardProps = {
  service: T_payment_service;
};

/** A service with its payment status and the hired provider's actions. */
export function PaymentCard({ service }: PaymentCardProps) {
  const { paymentStatus, invoiceUrl } = service;

  return (
    <article className="relative flex flex-col gap-4 rounded-xl border bg-card p-4 shadow-sm sm:p-5">
      <JobSummary
        title={service.title}
        status={paymentStatus ?? "not_paid"}
        date={service.createdAt}
        locationText={service.locationText}
        price={service.acceptedOfferPrice ?? 0}
        currency={service.currency || "AUD"}
        categoryName={service.category?.name ?? "General"}
        description={service.description}
      />
      {service.selectedProviderInfo && (
        <RequestProviderSection provider={service.selectedProviderInfo}>
          {paymentStatus === "pending" && <PayNowDialog service={service} />}
          {paymentStatus === "succeeded" && invoiceUrl && (
            <Button asChild variant="outline" className={PAYMENT_ACTION_CLASS}>
              <a href={invoiceUrl} target="_blank" rel="noopener noreferrer">
                View Receipt
              </a>
            </Button>
          )}
          {paymentStatus === "refunded" && (
            <RefundDetailsDialog jobId={service.id} />
          )}
        </RequestProviderSection>
      )}
    </article>
  );
}
