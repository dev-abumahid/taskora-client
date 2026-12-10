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
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import { useCancelSubscriptionMutation } from "@/redux/apis/seeker.api";
import { cn } from "cn";
import { ChevronRight, LoaderCircle } from "lucide-react";
import { useState } from "react";
import { useForm, useWatch } from "react-hook-form";
import { NoticeBox } from "./notice-box";

const REASONS = [
  {
    value: "service_quality_not_met",
    label: "Service quality did not meet expectations",
  },
  {
    value: "tasks_not_completed_properly",
    label: "Tasks were not completed properly",
  },
  {
    value: "communication_issues_with_provider",
    label: "Communication issues with provider",
  },
  {
    value: "provider_unprofessional_behavior",
    label: "Provider unprofessional behavior",
  },
  { value: "moving_to_new_location", label: "Moving to a new location" },
  { value: "other", label: "Other" },
] as const;

type SubscriptionValues = {
  reason: string;
  customReason: string;
};

const DEFAULT_VALUES: SubscriptionValues = { reason: "", customReason: "" };

type CancelSubscriptionDialogProps = {
  jobId: string;
  className?: string;
};

/** "Cancel Subscription" for a long-term service (POST /subscriptions/{id}/cancel). */
export function CancelSubscriptionDialog({
  jobId,
  className,
}: CancelSubscriptionDialogProps) {
  const [open, setOpen] = useState(false);
  const [cancelSubscription, { isLoading, error, reset: resetMutation }] =
    useCancelSubscriptionMutation();
  const {
    control,
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<SubscriptionValues>({ defaultValues: DEFAULT_VALUES });
  const isOther = useWatch({ control, name: "reason" }) === "other";

  const onOpenChange = (next: boolean) => {
    if (next) {
      reset(DEFAULT_VALUES);
      resetMutation();
    }
    setOpen(next);
  };

  const onSubmit = handleSubmit(async ({ reason, customReason }) => {
    const text = customReason.trim();
    const result = await cancelSubscription({
      jobId,
      body: { reason, ...(text && { customReason: text }) },
    });
    if (!("error" in result)) setOpen(false);
  });

  const formError =
    errors.reason?.message ??
    errors.customReason?.message ??
    (error && getApiErrorMessage(error, "Could not cancel the subscription."));

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button
          type="button"
          variant="outline"
          className={cn("h-11", className)}
        >
          Cancel Subscription
        </Button>
      </DialogTrigger>
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>Cancel Subscription</DialogTitle>
          <DialogDescription>
            Please provide the reason for the cancel subscription request so we
            can assist you better.
          </DialogDescription>
        </DialogHeader>

        <form
          id={`cancel-subscription-${jobId}`}
          onSubmit={(event) => void onSubmit(event)}
          className="flex flex-col gap-5"
        >
          <NoticeBox title="Important">
            To terminate your subscription, a minimum 14-day notice period is
            required.
          </NoticeBox>

          <fieldset className="flex flex-col gap-3 rounded-xl bg-muted/60 p-4">
            <legend className="sr-only">Cancellation Reasons</legend>
            <p aria-hidden className="text-base font-medium text-foreground">
              Cancellation Reasons
            </p>
            {REASONS.map((reason) => (
              <label
                key={reason.value}
                className="flex cursor-pointer items-center gap-3 text-sm text-foreground"
              >
                <input
                  type="radio"
                  value={reason.value}
                  className="size-4 accent-destructive"
                  {...register("reason", {
                    required: "Please select a reason.",
                  })}
                />
                {reason.label}
              </label>
            ))}
            <label className="mt-1 flex flex-col gap-2">
              <span className="sr-only">Write a reason</span>
              <Textarea
                rows={5}
                placeholder="Write a reason"
                className="min-h-28 bg-card"
                {...register("customReason", {
                  validate: (value, values) =>
                    values.reason !== "other" ||
                    value.trim().length > 0 ||
                    'Please provide more details for "Other".',
                })}
                aria-required={isOther}
              />
            </label>
          </fieldset>

          {formError && (
            <p role="alert" className="text-sm text-destructive">
              {formError}
            </p>
          )}
        </form>

        <DialogFooter className="gap-3 sm:gap-3">
          <DialogClose asChild>
            <Button type="button" variant="outline" className="h-11 sm:flex-1">
              Cancel
            </Button>
          </DialogClose>
          <Button
            type="submit"
            form={`cancel-subscription-${jobId}`}
            disabled={isLoading}
            className="h-11 sm:flex-1"
          >
            {isLoading && <LoaderCircle className="animate-spin" aria-hidden />}
            Submit Request
            <ChevronRight data-icon="inline-end" aria-hidden />
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
