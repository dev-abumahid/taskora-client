import type { CountTab } from "@/components/provider-jobs/count-tabs";
import type { T_request_status } from "@/types/seeker";

export const REQUEST_TABS: CountTab<T_request_status>[] = [
  { value: "requested", label: "Requested" },
  { value: "in_progress", label: "In Progress" },
  { value: "completed", label: "Completed" },
  { value: "cancelled", label: "Cancelled" },
];
