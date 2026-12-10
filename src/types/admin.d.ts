/** Seeker / provider split of an admin dashboard metric. */
export type T_admin_metric_group = {
  seeker: number;
  provider: number;
  total: number;
};

/** GET /admin/dashboard/summary */
export type T_admin_dashboard_summary = {
  user: T_admin_metric_group;
  jobs: T_admin_metric_group;
  /** In cents. */
  revenue: T_admin_metric_group;
  pending_verifications: {
    total: number;
    pending: number;
    verified: number;
  };
  currency: string;
};

/** GET /admin/dashboard/charts/revenue?year= */
export type T_admin_revenue_chart = {
  year: number;
  monthlyRevenue: { month: string; value: number }[];
  revenueChangePercent: number;
};

/** GET /admin/dashboard/charts/jobs?year= */
export type T_admin_jobs_chart = {
  year: number;
  jobsOverview: { month: string; completed: number; active: number }[];
  jobChangePercent: number;
};

export type T_audit_log_item = {
  actorName: string;
  actorAvatarUrl?: string | null;
  action?: string | null;
  createdAt: string;
};

/** GET /admin/audit-logs */
export type T_audit_logs_page = {
  items: T_audit_log_item[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

/** "active" | "inactive" | "deleted" | "suspended" … */
export type T_admin_user_status = string;

/** Status filter on the admin user lists; "all" sends no filter. */
export type T_admin_user_status_filter = "all" | "active" | "inactive";

/** Entry in a seeker / provider detail's recent activity. */
export type T_admin_user_activity = { type: string; title: string };

/** Query for GET /admin/seekers (and /admin/providers). */
export type T_admin_users_query = {
  page: number;
  search?: string;
  isActive?: boolean;
};

/** Row of GET /admin/seekers */
export type T_admin_seeker = {
  id: string;
  name?: string | null;
  email?: string | null;
  status: T_admin_user_status;
  totalJobs: number;
  joinedAt: string;
};

export type T_admin_seekers_page = {
  items: T_admin_seeker[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

/** GET /admin/seekers/:id */
export type T_admin_seeker_detail = {
  id: string;
  name: string;
  email: string;
  status: T_admin_user_status;
  totalJobs: number;
  joinedAt: string;
  phone?: string | null;
  recentActivity?: T_admin_user_activity[] | null;
};

/** Row of GET /admin/providers */
export type T_admin_provider = {
  id: string;
  name?: string | null;
  category?: string | null;
  /** May arrive as a string, e.g. "4.5". */
  rating?: number | string | null;
  status: T_admin_user_status;
  joinedAt: string;
  /** In dollars. */
  totalEarnings: number;
  currency: string;
  verificationStatus: string;
};

export type T_admin_providers_page = {
  items: T_admin_provider[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

/** GET /admin/providers/:id */
export type T_admin_provider_detail = T_admin_provider & {
  email?: string | null;
  phone?: string | null;
  recentActivity?: T_admin_user_activity[] | null;
};

/** Tabs of the provider verification list. */
export type T_verification_status = "pending" | "approved" | "rejected";

/** Query for GET /admin/providers/verification-submissions */
export type T_verification_submissions_query = {
  status: T_verification_status;
  /** 1–12; omitted for all months. */
  month?: number;
};

/** A provider's verification submission. */
export type T_verification_submission = {
  /** Provider id, used to open the verification details. */
  id: string;
  name?: string | null;
  submissionDate?: string | null;
  categories: string[];
};

/** BUSINESS | IDENTITY | SELFIE | RIGHT_TO_WORK | POLICE_CHECK */
export type T_verification_step_type = string;

/** A document attached to a verification step (private blob URL). */
export type T_verification_file = {
  fileUrl: string;
  label?: string | null;
};

/** One step of a provider's verification, reviewed on its own. */
export type T_verification_step = {
  id: string;
  stepType: T_verification_step_type;
  /** "submitted" (awaiting review), "approved", "rejected", … */
  status: string;
  abn?: string | null;
  identityType?: string | null;
  idNumber?: string | null;
  rightToWorkStatus?: string | null;
  policeRefNo?: string | null;
  citizenDocumentType?: string | null;
  rejectionReason?: string | null;
  rejectionNote?: string | null;
  /** `file`, `files[]` and their passport / VEVO URLs, flattened. */
  files: T_verification_file[];
};

/** GET /admin/providers/:id/verification */
export type T_verification_case = {
  status: string;
  steps: T_verification_step[];
};

export type T_verification_rejection_reason =
  | "INCOMPLETE_DOCUMENTS"
  | "DOCUMENT_NOT_VALID"
  | "SUSPECTED_FRAUD"
  | "OTHER";

/** PATCH /admin/providers/verification/steps/:stepId */
export type T_verification_step_update = {
  stepId: string;
  /** Provider whose verification is refreshed afterwards. */
  providerId: string;
  status: "approved" | "rejected";
  rejectionReason?: T_verification_rejection_reason;
  rejectionNote?: string;
};

/** Tabs of the certification list. */
export type T_certification_status = "pending" | "accepted" | "rejected";

/** Query for GET /admin/certifications */
export type T_certifications_query = {
  status: T_certification_status;
  /** 1–12; omitted for all months. */
  month?: number;
};

/** A provider's licence / certification awaiting or after review. */
export type T_certification = {
  id: string;
  providerId: string;
  providerName?: string | null;
  providerAvatarUrl?: string | null;
  submittedOn?: string | null;
};

/** "pending" | "accepted" | "rejected" */
export type T_certification_review_status = string;

/** GET /admin/certifications/:id */
export type T_certification_details = {
  id: string;
  name?: string | null;
  licenseNumber?: string | null;
  licenseType?: string | null;
  state?: string | null;
  postcode?: string | null;
  status: T_certification_review_status;
  isVerified: boolean;
  submittedOn?: string | null;
};

/** PATCH /admin/certifications/:id */
export type T_certification_status_update = {
  id: string;
  status: "accepted" | "rejected";
};

/** GET /admin/payments/summary — amounts in cents. */
export type T_admin_payment_summary = {
  platformRevenue: number;
  totalTransactions: number;
  totalRefunded: number;
  currency: string;
};

export type T_admin_payment_type = "payment" | "refund";

/** Query for GET /admin/payments; month and week are exclusive. */
export type T_admin_payments_query = {
  page: number;
  type?: T_admin_payment_type;
  /** 1–12 */
  month?: number;
  /** 1–53 */
  week?: number;
};

/** A transaction row — amount in dollars. */
export type T_admin_payment = {
  transactionId: string;
  type: string;
  senderName: string;
  senderEmail: string;
  amount: number;
  currency: string;
  date: string;
};

export type T_admin_payments_page = {
  items: T_admin_payment[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};
