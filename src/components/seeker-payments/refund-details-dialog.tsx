import { QueryState } from "@/components/shared/query-state";
import { durationLabel } from "@/components/seeker-service-details/service-details-utils";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import { formatMoney, formatSnakeCase } from "@/lib/format";
import { useGetServiceDetailQuery } from "@/redux/apis/seeker.api";
import type { T_service_detail } from "@/types/seeker";
import { useState } from "react";
import { InfoRows } from "./info-rows";
import { PAYMENT_ACTION_CLASS } from "./payment-tabs";
import { RefundPhotos } from "./refund-photos";

type RefundDetailsDialogProps = {
  jobId: string;
};

/** "View Refund Details": the service, why it was refunded and how much. */
export function RefundDetailsDialog({ jobId }: RefundDetailsDialogProps) {
  const [open, setOpen] = useState(false);
  const { data, isLoading, isError, refetch } = useGetServiceDetailQuery(
    jobId,
    { skip: !open },
  );
  const service = data?.data;

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button type="button" variant="outline" className={PAYMENT_ACTION_CLASS}>
          View Refund Details
        </Button>
      </DialogTrigger>
      <DialogContent className="max-h-[90vh] overflow-y-auto sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>Refunded Service Details</DialogTitle>
          <DialogDescription>
            See the task details that has been refunded
          </DialogDescription>
        </DialogHeader>
        <Separator />

        <QueryState
          isLoading={isLoading}
          isError={isError}
          isEmpty={!service?.refund}
          onRetry={refetch}
          loading={
            <div className="flex flex-col gap-3" aria-busy="true">
              <Skeleton className="h-7 w-2/3" />
              <Skeleton className="h-24" />
              <Skeleton className="h-16" />
            </div>
          }
          errorMessage="Failed to load the refund details."
          emptyMessage="No Data Found"
        >
          {service && <RefundDetails service={service} />}
        </QueryState>

        <DialogFooter>
          <DialogClose asChild>
            <Button type="button" variant="outline" className="w-full">
              Close
            </Button>
          </DialogClose>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}

function RefundDetails({ service }: { service: T_service_detail }) {
  const refund = service.refund;
  if (!refund) return null;
  const days = service.scheduledDays?.length
    ? ` (${service.scheduledDays.join(", ")})`
    : "";
  const attachments = refund.attachments ?? [];

  return (
    <div className="flex flex-col gap-4">
      <h3 className="text-xl font-semibold text-primary">{service.title}</h3>
      <InfoRows
        rows={[
          { label: "Location", value: service.locationText || "N/A" },
          { label: "Category", value: service.category?.name || "N/A" },
          {
            label: "Duration",
            value: `${durationLabel(service.serviceDuration)}${days}`,
          },
          {
            label: "Offer Accepted",
            value: formatMoney(
              service.acceptedOfferPrice ?? 0,
              service.currency || "AUD",
            ),
          },
        ]}
      />
      <Separator />
      <DetailBlock title="Refund Reason">
        {formatSnakeCase(refund.reason) || "No Reason"}
      </DetailBlock>
      <Separator />
      <DetailBlock title="Description">
        {refund.comment || "No Description"}
      </DetailBlock>
      {attachments.length > 0 && (
        <>
          <Separator />
          <section className="flex flex-col gap-2">
            <h4 className="font-semibold text-foreground">Photos</h4>
            <RefundPhotos
              attachments={attachments}
              label={`${service.title} refund`}
            />
          </section>
        </>
      )}
      <Separator />
      <div className="flex items-center justify-between gap-2">
        <span className="font-medium text-primary">Refunded</span>
        <span className="font-semibold text-foreground">
          {formatMoney(refund.amount, service.currency || "AUD")}
        </span>
      </div>
    </div>
  );
}

function DetailBlock({
  title,
  children,
}: {
  title: string;
  children: string;
}) {
  return (
    <section className="flex flex-col gap-1">
      <h4 className="font-semibold text-foreground">{title}</h4>
      <p className="text-sm break-words whitespace-pre-line text-muted-foreground">
        {children}
      </p>
    </section>
  );
}
