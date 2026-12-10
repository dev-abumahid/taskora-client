import { Button } from "@/components/ui/button";
import { getApiErrorMessage } from "@/lib/api-error";
import { useUpdateCertificationStatusMutation } from "@/redux/apis/admin.api";
import { Check, LoaderCircle, X } from "lucide-react";

/** Reject or Approve (accept) a pending certification. */
export function CertificationActions({
  certificationId,
}: {
  certificationId: string;
}) {
  const [updateStatus, { isLoading, error, originalArgs }] =
    useUpdateCertificationStatusMutation();
  const pending = isLoading ? originalArgs?.status : undefined;

  const update = (status: "accepted" | "rejected") =>
    void updateStatus({ id: certificationId, status });

  return (
    <div className="space-y-2">
      {error && (
        <p role="alert" className="text-sm text-destructive">
          {getApiErrorMessage(error, "Could not update this certification.")}
        </p>
      )}
      <div className="grid grid-cols-2 gap-3">
        <Button
          type="button"
          variant="outline"
          disabled={isLoading}
          className="border-destructive text-destructive hover:bg-destructive/10 hover:text-destructive"
          onClick={() => update("rejected")}
        >
          {pending === "rejected" ? (
            <LoaderCircle className="animate-spin" aria-hidden />
          ) : (
            <X aria-hidden />
          )}
          Reject
        </Button>
        <Button
          type="button"
          disabled={isLoading}
          className="bg-success text-success-foreground hover:bg-success/90"
          onClick={() => update("accepted")}
        >
          {pending === "accepted" ? (
            <LoaderCircle className="animate-spin" aria-hidden />
          ) : (
            <Check aria-hidden />
          )}
          Approve
        </Button>
      </div>
    </div>
  );
}
