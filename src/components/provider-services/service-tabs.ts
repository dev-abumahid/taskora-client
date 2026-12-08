import type { CountTab } from "@/components/provider-jobs/count-tabs";
import type { T_job_status_update, T_service_status } from "@/types/provider";

export const SERVICE_TABS: CountTab<T_service_status>[] = [
  { value: "to_do", label: "To Do" },
  { value: "in_progress", label: "In Progress" },
  { value: "completed", label: "Completed" },
  { value: "cancelled", label: "Cancelled" },
];

/** The next step a provider can take on a service, if any. */
export const NEXT_STATUS: Partial<
  Record<string, { status: T_job_status_update["status"]; label: string }>
> = {
  to_do: { status: "in_progress", label: "Mark as In Progress" },
  in_progress: { status: "completed", label: "Mark as Completed" },
};
