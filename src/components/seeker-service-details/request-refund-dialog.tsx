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
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import { useRequestRefundMutation } from "@/redux/apis/seeker.api";
import { useUploadFilesMutation } from "@/redux/apis/storage.api";
import { cn } from "cn";
import { ChevronRight, LoaderCircle } from "lucide-react";
import { useId, useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { ImagePickerField } from "./image-picker-field";

const REASONS = [
  { value: "poor_service_quality", label: "Poor service quality" },
  { value: "wrong_service_provided", label: "Service not as described" },
  { value: "service_not_completed", label: "Work incomplete" },
  { value: "provider_no_show", label: "Provider no show" },
  { value: "safety_concern", label: "Safety concern" },
  { value: "other", label: "Other" },
] as const;

type RefundValues = {
  reason: string;
  comments: string;
  evidence: File[];
};

const DEFAULT_VALUES: RefundValues = {
  reason: "poor_service_quality",
  comments: "",
  evidence: [],
};

type RequestRefundDialogProps = {
  jobId: string;
  className?: string;
};

/**
 * "Request Refund" for a completed service: uploads any evidence photos,
 * then POST /jobs/refund-request.
 */
export function RequestRefundDialog({
  jobId,
  className,
}: RequestRefundDialogProps) {
  const [open, setOpen] = useState(false);
  const commentId = useId();
  const [uploadFiles, upload] = useUploadFilesMutation();
  const [requestRefund, refund] = useRequestRefundMutation();
  const {
    control,
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<RefundValues>({ defaultValues: DEFAULT_VALUES });
  const isSubmitting = upload.isLoading || refund.isLoading;

  const onOpenChange = (next: boolean) => {
    if (next) {
      reset(DEFAULT_VALUES);
      upload.reset();
      refund.reset();
    }
    setOpen(next);
  };

  const onSubmit = handleSubmit(async ({ reason, comments, evidence }) => {
    let evidenceUrls: string[] = [];
    if (evidence.length > 0) {
      const uploaded = await uploadFiles({
        files: evidence,
        folder: "refund-requests",
      });
      if ("error" in uploaded) return;
      evidenceUrls = (uploaded.data ?? []).map((file) => file.url);
    }
    const result = await requestRefund({
      jobId,
      reason,
      comments: comments.trim(),
      evidenceUrls,
    });
    if (!("error" in result)) setOpen(false);
  });

  const apiError = upload.error ?? refund.error;

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button type="button" className={cn("h-11", className)}>
          Request Refund
        </Button>
      </DialogTrigger>
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>Request a Refund</DialogTitle>
          <DialogDescription>
            Please provide the reason for the refund request so we can assist
            you better.
          </DialogDescription>
        </DialogHeader>

        <form
          id={`refund-${jobId}`}
          onSubmit={(event) => void onSubmit(event)}
          className="flex flex-col gap-5"
        >
          <div className="flex flex-col gap-2">
            <span className="text-sm font-medium text-foreground">
              Reason for refund request
            </span>
            <Controller
              control={control}
              name="reason"
              render={({ field }) => (
                <Select value={field.value} onValueChange={field.onChange}>
                  <SelectTrigger
                    aria-label="Reason for refund request"
                    className="w-full data-[size=default]:h-11"
                  >
                    <SelectValue placeholder="Pick a reason" />
                  </SelectTrigger>
                  <SelectContent position="popper">
                    {REASONS.map((reason) => (
                      <SelectItem key={reason.value} value={reason.value}>
                        {reason.label}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              )}
            />
          </div>

          <div className="flex flex-col gap-2">
            <label
              htmlFor={commentId}
              className="text-sm font-medium text-foreground"
            >
              Comment <span className="text-destructive">*</span>
            </label>
            <Textarea
              id={commentId}
              rows={5}
              placeholder="Explain the issue in detail..."
              className="min-h-28"
              aria-invalid={Boolean(errors.comments)}
              {...register("comments", {
                validate: (value) =>
                  value.trim().length > 0 ||
                  "Please enter a comment for your request.",
              })}
            />
            {errors.comments && (
              <p role="alert" className="text-xs text-destructive">
                {errors.comments.message}
              </p>
            )}
          </div>

          <Controller
            control={control}
            name="evidence"
            render={({ field }) => (
              <ImagePickerField
                label="Upload evidence photos (optional)"
                files={field.value}
                onFilesChange={field.onChange}
              />
            )}
          />

          {apiError && (
            <p role="alert" className="text-sm text-destructive">
              {getApiErrorMessage(apiError, "Could not send the request.")}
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
            form={`refund-${jobId}`}
            disabled={isSubmitting}
            className="h-11 sm:flex-1"
          >
            {isSubmitting && (
              <LoaderCircle className="animate-spin" aria-hidden />
            )}
            Submit Request
            <ChevronRight data-icon="inline-end" aria-hidden />
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
