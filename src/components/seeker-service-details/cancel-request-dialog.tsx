import { QueryState } from "@/components/shared/query-state";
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
import { getApiErrorMessage } from "@/lib/api-error";
import { formatMoney } from "@/lib/format";
import {
  useCancelServiceMutation,
  useGetCancelPreviewQuery,
} from "@/redux/apis/seeker.api";
import { skipToken } from "@reduxjs/toolkit/query";
import { cn } from "cn";
import { LoaderCircle } from "lucide-react";
import { useState } from "react";
import { NoticeBox } from "./notice-box";

type CancelRequestDialogProps = {
  jobId: string;
  onCancelled: () => void;
  className?: string;
};

function SummaryRow({
  label,
  value,
  highlight = false,
}: {
  label: string;
  value: string;
  highlight?: boolean;
}) {
  return (
    <div
      className={cn(
        "flex items-center justify-between gap-4 text-base",
        highlight ? "text-primary" : "text-muted-foreground",
      )}
    >
      <dt className="font-medium">{label}</dt>
      <dd className={cn("font-semibold", !highlight && "text-foreground")}>
        {value}
      </dd>
    </div>
  );
}

/**
 * "Cancel Request" for a short-term service: shows the fee and refund from
 * GET /jobs/{id}/cancel-preview, then POST /jobs/{id}/cancel.
 */
export function CancelRequestDialog({
  jobId,
  onCancelled,
  className,
}: CancelRequestDialogProps) {
  const [open, setOpen] = useState(false);
  const preview = useGetCancelPreviewQuery(open ? jobId : skipToken, {
    refetchOnMountOrArgChange: true,
  });
  const [cancelService, { isLoading, error, reset }] =
    useCancelServiceMutation();
  const data = preview.data?.data;

  const onOpenChange = (next: boolean) => {
    if (next) reset();
    setOpen(next);
  };

  const confirm = async () => {
    const result = await cancelService(jobId);
    if ("error" in result) return;
    setOpen(false);
    onCancelled();
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button type="button" className={cn("h-11", className)}>
          Cancel Request
        </Button>
      </DialogTrigger>
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>Cancel Service Request</DialogTitle>
          <DialogDescription className="sr-only">
            Review the cancellation fee and your refund before confirming.
          </DialogDescription>
        </DialogHeader>

        <QueryState
          isLoading={preview.isLoading || preview.isFetching}
          isError={preview.isError}
          isEmpty={!data}
          onRetry={() => void preview.refetch()}
          loading={<Skeleton className="h-60 rounded-xl" />}
          errorMessage={getApiErrorMessage(
            preview.error,
            "Could not load the cancellation summary.",
          )}
          emptyMessage="No cancellation summary available."
        >
          {data && (
            <div className="flex flex-col gap-5">
              <NoticeBox>
                Cancelling within 48 hours of the scheduled service time will
                incur a{" "}
                <strong className="font-semibold text-foreground">
                  {formatMoney(data.cancellationFee, data.currency)}{" "}
                  administrative fee
                </strong>
                .
              </NoticeBox>
              <section className="flex flex-col gap-3">
                <h3 className="text-lg font-medium text-foreground">
                  Payment Summary
                </h3>
                <dl className="flex flex-col gap-3">
                  <SummaryRow
                    label="Total Paid"
                    value={formatMoney(data.paidAmount, data.currency)}
                  />
                  <SummaryRow
                    label="Administrative fee"
                    value={formatMoney(data.cancellationFee, data.currency)}
                  />
                  <Separator />
                  <SummaryRow
                    label="Refund Amount"
                    value={formatMoney(data.refundedAmount, data.currency)}
                    highlight
                  />
                </dl>
                <p className="text-sm text-muted-foreground">
                  The refund will be processed to your original payment method.
                </p>
              </section>
            </div>
          )}
        </QueryState>

        {error && (
          <p role="alert" className="text-sm text-destructive">
            {getApiErrorMessage(error, "Could not cancel the service.")}
          </p>
        )}

        <DialogFooter className="gap-3 sm:gap-3">
          <DialogClose asChild>
            <Button type="button" variant="outline" className="h-11 sm:flex-1">
              Go Back
            </Button>
          </DialogClose>
          <Button
            type="button"
            disabled={!data || isLoading}
            onClick={() => void confirm()}
            className="h-11 sm:flex-1"
          >
            {isLoading && <LoaderCircle className="animate-spin" aria-hidden />}
            Confirm Cancellation
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
