import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import type { T_service_detail } from "@/types/seeker";
import { Link } from "react-router";
import { BudgetStatus } from "./budget-status";
import { CancelRequestDialog } from "./cancel-request-dialog";
import { CancelSubscriptionDialog } from "./cancel-subscription-dialog";
import { ContractDialog } from "./contract-dialog";
import { DeleteJobDialog } from "./delete-job-dialog";
import { RequestRefundDialog } from "./request-refund-dialog";

type ServiceActionsProps = {
  service: T_service_detail;
  step: number;
  /** After the service is deleted or cancelled. */
  onClosed: () => void;
};

const BUTTON = "w-full lg:w-auto lg:min-w-45";

/**
 * Price status plus the actions for the service's stage (_serviceActions in
 * Flutter): View Bids while open; contract / cancel subscription for
 * long-term services; cancel request for short-term ones; refund once done.
 */
export function ServiceActions({
  service,
  step,
  onClosed,
}: ServiceActionsProps) {
  const longTerm = !service.shortTerm;
  const paid =
    service.paymentStatus === "subscription_ongoing" ||
    service.paymentStatus === "succeeded";

  return (
    <div className="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
      <BudgetStatus service={service} />
      <div className="flex flex-col gap-3 lg:flex-row lg:flex-wrap lg:justify-end">
        {step <= 1 && (
          <>
            <Button asChild className={`h-11 ${BUTTON}`}>
              <Link to={PATHS.seekerTaskBids(service.id)}>View Bids</Link>
            </Button>
            {service.status.toLowerCase() === "posted" && (
              <DeleteJobDialog
                jobId={service.id}
                onDeleted={onClosed}
                className={`h-11 sm:hidden ${BUTTON}`}
              />
            )}
          </>
        )}

        {step >= 2 && longTerm && paid && (
          <ContractDialog jobId={service.id} className={BUTTON} />
        )}
        {(step === 2 || step === 3) &&
          longTerm &&
          service.subscriptionActive &&
          service.paymentStatus !== "refunded" && (
            <CancelSubscriptionDialog jobId={service.id} className={BUTTON} />
          )}
        {step >= 2 && step < 5 && !longTerm && (
          <CancelRequestDialog
            jobId={service.id}
            onCancelled={onClosed}
            className={BUTTON}
          />
        )}
        {step === 5 && (
          <RequestRefundDialog jobId={service.id} className={BUTTON} />
        )}
      </div>
    </div>
  );
}
