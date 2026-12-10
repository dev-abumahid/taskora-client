import { Button } from "@/components/ui/button";
import { getApiErrorMessage } from "@/lib/api-error";
import { useUpdateVerificationStepMutation } from "@/redux/apis/admin.api";
import { Check, LoaderCircle, X } from "lucide-react";
import { useState } from "react";
import { RejectVerificationDialog } from "./reject-verification-dialog";

type VerificationStepActionsProps = {
  stepId: string;
  providerId: string;
};

/** Reject (with a reason) or Approve a submitted step. */
export function VerificationStepActions({
  stepId,
  providerId,
}: VerificationStepActionsProps) {
  const [rejectOpen, setRejectOpen] = useState(false);
  const [updateStep, { isLoading, error }] =
    useUpdateVerificationStepMutation();

  const approve = () =>
    void updateStep({ stepId, providerId, status: "approved" });

  return (
    <div className="space-y-2">
      {error && (
        <p role="alert" className="text-sm text-destructive">
          {getApiErrorMessage(error, "Could not approve this step.")}
        </p>
      )}
      <div className="grid grid-cols-2 gap-3">
        <Button
          type="button"
          variant="outline"
          disabled={isLoading}
          className="border-destructive text-destructive hover:bg-destructive/10 hover:text-destructive"
          onClick={() => setRejectOpen(true)}
        >
          <X aria-hidden />
          Reject
        </Button>
        <Button
          type="button"
          disabled={isLoading}
          className="bg-success text-success-foreground hover:bg-success/90"
          onClick={approve}
        >
          {isLoading ? (
            <LoaderCircle className="animate-spin" aria-hidden />
          ) : (
            <Check aria-hidden />
          )}
          Approve
        </Button>
      </div>
      <RejectVerificationDialog
        open={rejectOpen}
        onOpenChange={setRejectOpen}
        stepId={stepId}
        providerId={providerId}
      />
    </div>
  );
}
