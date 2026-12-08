import { Button } from "@/components/ui/button";
import { getApiErrorMessage } from "@/lib/api-error";
import { useUpdateJobStatusMutation } from "@/redux/apis/provider.api";
import type { T_job_status_update } from "@/types/provider";
import { LoaderCircle } from "lucide-react";

type ServiceStatusActionProps = {
  jobId: string;
  nextStatus: T_job_status_update["status"];
  label: string;
};

/**
 * Moves a service to its next status (PATCH /jobs/{id}/status). On success
 * the lists and tab counts reload, so the card moves to its new tab.
 */
export function ServiceStatusAction({
  jobId,
  nextStatus,
  label,
}: ServiceStatusActionProps) {
  const [updateStatus, { isLoading, error }] = useUpdateJobStatusMutation();

  return (
    <div className="flex flex-col items-stretch gap-1 sm:items-end">
      <Button
        type="button"
        disabled={isLoading}
        onClick={() => void updateStatus({ jobId, status: nextStatus })}
        className="relative z-10 h-10 w-full px-5 font-semibold sm:w-auto"
      >
        {isLoading && <LoaderCircle className="animate-spin" aria-hidden />}
        {label}
      </Button>
      {error && (
        <p role="alert" className="text-xs text-destructive">
          {getApiErrorMessage(error, "Something went wrong")}
        </p>
      )}
    </div>
  );
}
