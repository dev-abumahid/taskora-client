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
