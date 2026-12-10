import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import { useUpdateVerificationStepMutation } from "@/redux/apis/admin.api";
import type { T_verification_rejection_reason } from "@/types/admin";
import { CircleX, LoaderCircle } from "lucide-react";
import { useForm, useWatch } from "react-hook-form";
import { REJECTION_REASONS } from "./verification-labels";

type RejectValues = {
  reason: T_verification_rejection_reason | "";
  note: string;
};

type RejectVerificationDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  stepId: string;
  providerId: string;
};

/** Picks a rejection reason (and a note for "Other"), then rejects the step. */
export function RejectVerificationDialog({
  open,
  onOpenChange,
  stepId,
  providerId,
}: RejectVerificationDialogProps) {
  const [updateStep, { isLoading, error, reset: resetMutation }] =
    useUpdateVerificationStepMutation();
  const {
    register,
    handleSubmit,
    control,
    reset,
    formState: { errors },
  } = useForm<RejectValues>({ defaultValues: { reason: "", note: "" } });
  const isOther = useWatch({ control, name: "reason" }) === "OTHER";

  const changeOpen = (next: boolean) => {
    if (!next) {
      reset();
      resetMutation();
    }
    onOpenChange(next);
  };

  const onSubmit = async ({ reason, note }: RejectValues) => {
    if (!reason) return;
    const result = await updateStep({
      stepId,
      providerId,
      status: "rejected",
      rejectionReason: reason,
      rejectionNote: reason === "OTHER" ? note.trim() : undefined,
    });
    if (!("error" in result)) changeOpen(false);
  };

  return (
    <Dialog open={open} onOpenChange={changeOpen}>
      <DialogContent className="sm:max-w-md">
        <form onSubmit={handleSubmit(onSubmit)} className="space-y-5">
          <DialogHeader>
            <DialogTitle className="flex items-center gap-2">
              <CircleX className="size-5 text-destructive" aria-hidden />
              Reject Verification?
            </DialogTitle>
            <DialogDescription>
              The provider will see the reason you choose.
            </DialogDescription>
          </DialogHeader>

          <fieldset className="space-y-2">
            <legend className="mb-2 text-sm font-semibold text-foreground">
              Select a reason
            </legend>
            {REJECTION_REASONS.map((option) => (
              <label
                key={option.value}
                className="flex cursor-pointer items-center gap-3 rounded-lg border px-3 py-2.5 text-sm has-checked:border-destructive has-checked:bg-destructive/5"
              >
                <input
                  type="radio"
                  value={option.value}
                  className="size-4 accent-destructive"
                  {...register("reason", {
                    required: "Select a reason",
                  })}
                />
                {option.label}
              </label>
            ))}
            {errors.reason && (
              <p role="alert" className="text-sm text-destructive">
                {errors.reason.message}
              </p>
            )}
          </fieldset>

          {isOther && (
            <div className="space-y-2">
              <label
                htmlFor="rejection-note"
                className="text-sm font-semibold text-foreground"
              >
                Reason for Rejection
              </label>
              <Textarea
                id="rejection-note"
                rows={4}
                placeholder="Write a reason..."
                aria-invalid={Boolean(errors.note)}
                {...register("note", {
                  validate: (value) =>
                    !isOther || value.trim() !== "" || "Write a reason",
                })}
              />
              {errors.note && (
                <p role="alert" className="text-sm text-destructive">
                  {errors.note.message}
                </p>
              )}
            </div>
          )}

          {error && (
            <p role="alert" className="text-sm text-destructive">
              {getApiErrorMessage(error, "Could not reject this step.")}
            </p>
          )}

          <DialogFooter>
            <DialogClose asChild>
              <Button type="button" variant="outline">
                Cancel
              </Button>
            </DialogClose>
            <Button type="submit" variant="destructive" disabled={isLoading}>
              {isLoading && (
                <LoaderCircle className="animate-spin" aria-hidden />
              )}
              Reject
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
