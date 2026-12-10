import type {
  T_admin_report,
  T_admin_report_detail,
  T_admin_reports_page,
  T_report_user,
} from "@/types/admin-report";

type RawRecord = Record<string, unknown>;

const record = (value: unknown): RawRecord =>
  typeof value === "object" && value !== null && !Array.isArray(value)
    ? (value as RawRecord)
    : {};

const text = (value: unknown) =>
  typeof value === "string" || typeof value === "number"
    ? String(value).trim()
    : "";

const optional = (value: unknown) => text(value) || undefined;

const count = (value: unknown, fallback: number) =>
  typeof value === "number" && Number.isFinite(value) ? value : fallback;

function toReportUser(raw: unknown): T_report_user {
  const user = record(raw);
  const email = text(user.email);
  const name = [text(user.firstName), text(user.lastName)]
    .filter(Boolean)
    .join(" ");
  return {
    id: text(user.id),
    email,
    name: name || email || "Unknown user",
    avatarUrl: optional(user.avatarUrl),
    role: optional(user.role),
  };
}

export function toAdminReport(raw: unknown): T_admin_report {
  const report = record(raw);
  return {
    id: text(report.id),
    reportRef: text(report.reportRef) || text(report.id),
    status: text(report.status),
    reportKind: text(report.reportKind),
    description: text(report.description),
    reporter: toReportUser(report.reporter),
    subjectUser: toReportUser(report.subjectUser),
    createdAt: text(report.createdAt),
    warningThreadId: optional(report.warningThreadId),
  };
}

export function toAdminReportDetail(raw: unknown): T_admin_report_detail {
  const report = record(raw);
  return {
    ...toAdminReport(report),
    dismissedReason: optional(report.dismissedReason),
    resolvedAt: optional(report.resolvedAt),
    warningMessage: optional(report.warningMessage),
    warnedAt: optional(report.warnedAt),
    suspensionDeadline: optional(report.suspensionDeadline),
    actionTaken: optional(report.action_taken ?? report.actionTaken),
  };
}

export function toAdminReportsPage(
  raw: unknown,
  page: number,
): T_admin_reports_page {
  const data = record(raw);
  const items = Array.isArray(data.items) ? data.items.map(toAdminReport) : [];
  return {
    items,
    total: count(data.total, items.length),
    page: count(data.page, page),
    limit: count(data.limit, items.length),
    totalPages: count(data.totalPages, 1),
  };
}
