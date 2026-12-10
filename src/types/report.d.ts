export type T_report_reason =
  | "abuse"
  | "fraud"
  | "spam"
  | "harassment"
  | "suspicious_activity"
  | "other";

export type T_reportable_user = {
  label: string;
  value: string;
};

export type T_report_attachment = {
  url: string;
  name: string;
  mimeType: string;
};

export type T_submit_report_request = {
  subjectUserId: string;
  reportKind: T_report_reason;
  description: string;
  attachments: T_report_attachment[];
};

export type T_provider_report_item = {
  id: string;
  subjectUserName: string;
  reportKind: T_report_reason;
  description: string;
  status: "pending" | "reviewed" | "resolved";
  createdAt: string;
};
