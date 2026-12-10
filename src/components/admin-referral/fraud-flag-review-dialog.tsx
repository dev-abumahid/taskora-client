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
import { useReviewFraudFlagMutation } from "@/redux/apis/admin-referral.api";
import type {
  T_admin_fraud_flag,
  T_fraud_flag_review,
} from "@/types/admin-referral";
import { LoaderCircle, ShieldCheck, ShieldX } from "lucide-react";
import { useId } from "react";
import { useForm, useWatch } from "react-hook-form";
import { ChoiceCards, type T_choice } from "./choice-cards";
import { ruleLabel } from "./fraud-flag-options";
import { RiskBadge } from "./risk-badge";

type ReviewValues = Pick<T_fraud_flag_review, "status" | "resolutionNote">;

const DECISIONS: T_choice[] = [
  {
    value: "cleared",
    title: "Clear Flag",
    subtitle: "False alarm / legitimate activity",
    icon: ShieldCheck,
  },
  {
    value: "confirmed",
    title: "Confirm Fraud",
    subtitle: "Rule violation / invalid referral",
    icon: ShieldX,
  },
];

const PLACEHOLDERS: Record<ReviewValues["status"], string> = {
  cleared:
    "e.g. Identity verified via customer support. Shared device explained.",
  confirmed:
    "e.g. Confirmed duplicate account self-referral through IP and payment card match.",
};

type FraudFlagReviewDialogProps = {
  flag: T_admin_fraud_flag | null;
  onClose: () => void;
  onDone: (message: string) => void;
};

/** Clear or confirm a fraud flag with a resolution note. */
export function FraudFlagReviewDialog({
  flag,
  onClose,
  onDone,
}: FraudFlagReviewDialogProps) {
  const [review, { isLoading, error, reset: resetRequest }] =
    useReviewFraudFlagMutation();

  const close = () => {
    if (isLoading) return;
    resetRequest();
    onClose();
  };

  return (
    <Dialog open={flag !== null} onOpenChange={(open) => !open && close()}>
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>Review Fraud Flag</DialogTitle>
          <DialogDescription>
            Audit and resolve flagged referral interaction
          </DialogDescription>
        </DialogHeader>
        {flag && (
          <ReviewForm
            flag={flag}
            isSaving={isLoading}
            errorMessage={
              error ? getApiErrorMessage(error, "Resolution failed.") : null
            }
            onSubmit={async (values) => {
              const result = await review({
                id: flag.id,
                ...values,
                resolutionNote: values.resolutionNote.trim(),
                unholdReward: values.status === "cleared",
              });
              if ("error" in result) return;
              onDone(
                values.status === "cleared"
                  ? "Fraud flag cleared successfully."
                  : "Fraud confirmed successfully.",
              );
              close();
            }}
          />
        )}
      </DialogContent>
    </Dialog>
  );
}

type ReviewFormProps = {
  flag: T_admin_fraud_flag;
  isSaving: boolean;
  errorMessage: string | null;
  onSubmit: (values: ReviewValues) => Promise<void>;
};

/** Mounted per flag, so it starts from that flag's decision and note. */
function ReviewForm({
  flag,
  isSaving,
  errorMessage,
  onSubmit,
}: ReviewFormProps) {
  const noteId = useId();
  const {
    control,
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<ReviewValues>({
    defaultValues: {
      status: flag.status === "confirmed" ? "confirmed" : "cleared",
      resolutionNote: flag.resolutionNote ?? "",
    },
  });
  const status = useWatch({ control, name: "status" });

  return (
    <form onSubmit={handleSubmit(onSubmit)} noValidate className="space-y-5">
      <div className="space-y-1.5 rounded-lg border bg-muted/40 p-3 text-sm">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <p className="text-muted-foreground">
            Rule Triggered:{" "}
            <span className="font-semibold text-foreground">
              {ruleLabel(flag.rule)}
            </span>
          </p>
          <RiskBadge level={flag.riskLevel} label={`${flag.riskLevel} risk`} />
        </div>
        <p className="truncate text-xs text-muted-foreground">
          User: {flag.user?.email ?? "-"}
        </p>
        {flag.relatedUser && (
          <p className="truncate text-xs text-muted-foreground">
            Matched with: {flag.relatedUser.email}
          </p>
        )}
      </div>

      <ChoiceCards
        legend="Audit Decision *"
        choices={DECISIONS}
        registration={register("status")}
        className="grid-cols-2 sm:grid-cols-2"
      />
      <p className="text-xs text-muted-foreground">
        {status === "cleared"
          ? "Clearing releases any reward held by this flag."
          : "Confirming keeps any related reward on hold."}
      </p>

      <div className="space-y-1.5">
        <label htmlFor={noteId} className="text-sm font-medium text-foreground">
          Resolution Note{" "}
          <span className="text-destructive" aria-hidden>
            *
          </span>
        </label>
        <Textarea
          id={noteId}
          rows={4}
          placeholder={PLACEHOLDERS[status]}
          aria-invalid={Boolean(errors.resolutionNote)}
          {...register("resolutionNote", {
            validate: (value) =>
              value.trim() !== "" ||
              "Resolution note is required for the audit trail",
          })}
        />
        {errors.resolutionNote && (
          <p role="alert" className="text-xs text-destructive">
            {errors.resolutionNote.message}
          </p>
        )}
      </div>

      {errorMessage && (
        <p
          role="alert"
          className="rounded-lg border border-destructive/30 bg-destructive/10 px-3 py-2 text-sm text-destructive"
        >
          {errorMessage}
        </p>
      )}

      <DialogFooter>
        <DialogClose asChild>
          <Button type="button" variant="outline" disabled={isSaving}>
            Cancel
          </Button>
        </DialogClose>
        <Button
          type="submit"
          variant={status === "confirmed" ? "destructive" : "default"}
          disabled={isSaving}
        >
          {isSaving && <LoaderCircle className="animate-spin" aria-hidden />}
          {status === "cleared"
            ? "Submit Resolution (Clear)"
            : "Submit Resolution (Confirm)"}
        </Button>
      </DialogFooter>
    </form>
  );
}
