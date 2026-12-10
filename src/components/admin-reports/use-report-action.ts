import {
  useDismissReportMutation,
  useSuspendReportedUserMutation,
  useWarnReportedUserMutation,
} from "@/redux/apis/admin-report.api";
import type { T_report_action } from "@/types/admin-report";

/** The mutation behind a report decision. */
export function useReportAction(action: T_report_action | null) {
  const dismiss = useDismissReportMutation();
  const warn = useWarnReportedUserMutation();
  const suspend = useSuspendReportedUserMutation();
  const [trigger, state] =
    action === "warn" ? warn : action === "suspend" ? suspend : dismiss;
  return { trigger, state };
}
