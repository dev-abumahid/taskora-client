/** Tabs of the admin reports page; also the `status` list filter. */
export type T_admin_report_tab = "pending" | "processed";

export type T_admin_reports_query = {
  page: number;
  status: T_admin_report_tab;
  /** 1–12 */
  month?: number;
};

export type T_report_user = {
  id: string;
  email: string;
  /** First and last name, or the email when there is none. */
  name: string;
  avatarUrl?: string;
  role?: string;
};

export type T_admin_report = {
  id: string;
  /** Human-readable id, e.g. "RPT-0012". */
  reportRef: string;
  status: string;
  /** Reason, e.g. "fraud", "harassment". */
  reportKind: string;
  description: string;
  reporter: T_report_user;
  subjectUser: T_report_user;
  createdAt: string;
  /** Set once a warning was sent; its chat can be exported. */
  warningThreadId?: string;
};

export type T_admin_report_detail = T_admin_report & {
  dismissedReason?: string;
  resolvedAt?: string;
  warningMessage?: string;
  warnedAt?: string;
  suspensionDeadline?: string;
  /** e.g. "warning_sent", "dismissed", "suspended". */
  actionTaken?: string;
};

export type T_admin_reports_page = {
  items: T_admin_report[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

/** What an admin can do with a pending report. */
export type T_report_action = "dismiss" | "warn" | "suspend";
