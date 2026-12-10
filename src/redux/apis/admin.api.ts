import type {
  T_admin_dashboard_summary,
  T_admin_jobs_chart,
  T_admin_payment_summary,
  T_admin_payments_page,
  T_admin_payments_query,
  T_admin_provider_detail,
  T_admin_providers_page,
  T_admin_revenue_chart,
  T_admin_seeker_detail,
  T_admin_seekers_page,
  T_admin_users_query,
  T_audit_logs_page,
  T_certification,
  T_certification_details,
  T_certification_status_update,
  T_certifications_query,
  T_verification_case,
  T_verification_step_update,
  T_verification_submission,
  T_verification_submissions_query,
} from "@/types/admin";
import type { ApiResponse } from "@/types/global.types";
import { baseApi } from "../baseApi";
import { toVerificationCase } from "./verification-normalize";

/** Same page size as the Flutter admin app. */
export const AUDIT_LOG_PAGE_SIZE = 30;
export const ADMIN_USERS_PAGE_SIZE = 30;
export const ADMIN_PAYMENTS_PAGE_SIZE = 30;

/** Query string shared by the seeker and provider lists. */
const userListParams = ({ page, search, isActive }: T_admin_users_query) => ({
  page,
  limit: ADMIN_USERS_PAGE_SIZE,
  sortBy: "createdAt",
  order: "DESC",
  ...(search ? { search } : {}),
  ...(isActive === undefined ? {} : { isActive }),
});

/** Lists may come as `data: [...]` or `data: { items: [...] }`. */
const listItems = (response: ApiResponse<unknown>) => {
  const raw = response.data;
  const items = Array.isArray(raw)
    ? raw
    : ((raw as { items?: unknown[] } | null)?.items ?? []);
  return items as Record<string, unknown>[];
};

const optionalText = (value: unknown) => (value == null ? null : String(value));

const toCertifications = (response: ApiResponse<unknown>): T_certification[] =>
  listItems(response).map((item) => ({
    id: String(item.id ?? ""),
    providerId: String(item.providerId ?? ""),
    providerName: optionalText(item.providerName),
    providerAvatarUrl: optionalText(item.providerAvatarUrl),
    submittedOn: optionalText(item.submittedOn),
  }));

/** The details may come wrapped in `data` or bare. */
const toCertificationDetails = (
  response: Record<string, unknown>,
): T_certification_details => {
  const raw =
    (response.data as Record<string, unknown> | undefined) ?? response;
  return {
    id: String(raw.id ?? ""),
    name: optionalText(raw.name),
    licenseNumber: optionalText(raw.licenseNumber),
    licenseType: optionalText(raw.licenseType),
    state: optionalText(raw.state),
    postcode: optionalText(raw.postcode),
    status: String(raw.status ?? "pending"),
    isVerified: raw.isVerified === true,
    submittedOn: optionalText(raw.submittedOn),
  };
};

const toSubmissions = (
  response: ApiResponse<unknown>,
): T_verification_submission[] =>
  listItems(response).map((item) => ({
    id: String(item.id ?? ""),
    name: optionalText(item.name),
    submissionDate:
      typeof item.submissionDate === "string" ? item.submissionDate : null,
    categories: Array.isArray(item.categories)
      ? item.categories.map(String)
      : [],
  }));

const adminApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Totals for the dashboard's summary cards. */
    getAdminDashboardSummary: builder.query<
      ApiResponse<T_admin_dashboard_summary>,
      void
    >({
      query: () => ({ url: "/admin/dashboard/summary", method: "GET" }),
      providesTags: ["ADMIN_DASHBOARD"],
    }),

    /** Platform revenue per month of the given year. */
    getAdminRevenueChart: builder.query<
      ApiResponse<T_admin_revenue_chart>,
      number
    >({
      query: (year) => ({
        url: "/admin/dashboard/charts/revenue",
        method: "GET",
        params: { year },
      }),
      providesTags: ["ADMIN_DASHBOARD"],
    }),

    /** Completed vs active jobs per month of the given year. */
    getAdminJobsChart: builder.query<ApiResponse<T_admin_jobs_chart>, number>({
      query: (year) => ({
        url: "/admin/dashboard/charts/jobs",
        method: "GET",
        params: { year },
      }),
      providesTags: ["ADMIN_DASHBOARD"],
    }),

    /** Latest platform activity, newest first; next page on scroll. */
    getAuditLogs: builder.infiniteQuery<
      ApiResponse<T_audit_logs_page>,
      void,
      number
    >({
      infiniteQueryOptions: {
        initialPageParam: 1,
        getNextPageParam: ({ data }) =>
          data.items.length > 0 && data.page < data.totalPages
            ? data.page + 1
            : undefined,
      },
      query: ({ pageParam }) => ({
        url: "/admin/audit-logs",
        method: "GET",
        params: {
          page: pageParam,
          limit: AUDIT_LOG_PAGE_SIZE,
          sortBy: "createdAt",
          order: "DESC",
        },
      }),
      providesTags: ["AUDIT_LOG"],
    }),

    /** One page of seekers, filtered by name / email and active state. */
    getAdminSeekers: builder.query<
      ApiResponse<T_admin_seekers_page>,
      T_admin_users_query
    >({
      query: (query) => ({
        url: "/admin/seekers",
        method: "GET",
        params: userListParams(query),
      }),
      providesTags: ["ADMIN_USER"],
    }),

    getAdminSeekerDetail: builder.query<
      ApiResponse<T_admin_seeker_detail>,
      string
    >({
      query: (seekerId) => ({
        url: `/admin/seekers/${seekerId}`,
        method: "GET",
      }),
      providesTags: ["ADMIN_USER"],
    }),

    /** One page of providers, filtered by name / email and active state. */
    getAdminProviders: builder.query<
      ApiResponse<T_admin_providers_page>,
      T_admin_users_query
    >({
      query: (query) => ({
        url: "/admin/providers",
        method: "GET",
        params: userListParams(query),
      }),
      providesTags: ["ADMIN_USER"],
    }),

    getAdminProviderDetail: builder.query<
      ApiResponse<T_admin_provider_detail>,
      string
    >({
      query: (providerId) => ({
        url: `/admin/providers/${providerId}`,
        method: "GET",
      }),
      providesTags: ["ADMIN_USER"],
    }),

    /** Providers' verification submissions by status, optionally by month. */
    getVerificationSubmissions: builder.query<
      T_verification_submission[],
      T_verification_submissions_query
    >({
      query: ({ status, month }) => ({
        url: "/admin/providers/verification-submissions",
        method: "GET",
        params: { status, ...(month ? { month } : {}) },
      }),
      transformResponse: toSubmissions,
      providesTags: ["VERIFICATION"],
    }),

    /** A provider's verification status and each step's documents. */
    getVerificationDetails: builder.query<T_verification_case, string>({
      query: (providerId) => ({
        url: `/admin/providers/${providerId}/verification`,
        method: "GET",
      }),
      transformResponse: toVerificationCase,
      providesTags: (_result, _error, providerId) => [
        { type: "VERIFICATION", id: providerId },
      ],
    }),

    /** Approves or rejects one verification step. */
    updateVerificationStep: builder.mutation<
      ApiResponse<unknown>,
      T_verification_step_update
    >({
      query: ({ stepId, status, rejectionReason, rejectionNote }) => ({
        url: `/admin/providers/verification/steps/${stepId}`,
        method: "PATCH",
        body: {
          status,
          ...(rejectionReason ? { rejectionReason } : {}),
          ...(rejectionNote ? { rejectionNote } : {}),
        },
      }),
      // The overall status, the lists and the dashboard count may change.
      invalidatesTags: ["VERIFICATION", "ADMIN_USER", "ADMIN_DASHBOARD"],
    }),

    /** Providers' certifications by review status, optionally by month. */
    getCertifications: builder.query<T_certification[], T_certifications_query>(
      {
        query: ({ status, month }) => ({
          url: "/admin/certifications",
          method: "GET",
          params: { status, ...(month ? { month } : {}) },
        }),
        transformResponse: toCertifications,
        providesTags: ["CERTIFICATION"],
        // Flutter reloaded the list every time the page opened.
        keepUnusedDataFor: 0,
      },
    ),

    /** One provider's certifications (ids for the detail cards). */
    getProviderCertifications: builder.query<T_certification[], string>({
      query: (providerId) => ({
        url: `/admin/providers/${providerId}/certifications`,
        method: "GET",
      }),
      transformResponse: toCertifications,
      providesTags: ["CERTIFICATION"],
    }),

    getCertificationDetails: builder.query<T_certification_details, string>({
      query: (id) => ({ url: `/admin/certifications/${id}`, method: "GET" }),
      transformResponse: toCertificationDetails,
      providesTags: (_result, _error, id) => [{ type: "CERTIFICATION", id }],
    }),

    /** Accepts or rejects a certification. */
    updateCertificationStatus: builder.mutation<
      ApiResponse<unknown>,
      T_certification_status_update
    >({
      query: ({ id, status }) => ({
        url: `/admin/certifications/${id}`,
        method: "PATCH",
        body: { status },
      }),
      invalidatesTags: ["CERTIFICATION"],
    }),

    /** Platform revenue, transaction count and refunds (cents). */
    getAdminPaymentSummary: builder.query<
      ApiResponse<T_admin_payment_summary>,
      void
    >({
      query: () => ({ url: "/admin/payments/summary", method: "GET" }),
      providesTags: ["ADMIN_PAYMENT"],
    }),

    /** Transaction history, by type and by month or week. */
    getAdminPayments: builder.query<
      ApiResponse<T_admin_payments_page>,
      T_admin_payments_query
    >({
      query: ({ page, type, month, week }) => ({
        url: "/admin/payments",
        method: "GET",
        params: {
          page,
          limit: ADMIN_PAYMENTS_PAGE_SIZE,
          sortBy: "createdAt",
          order: "DESC",
          ...(type ? { type } : {}),
          ...(month ? { month } : {}),
          ...(week ? { week } : {}),
        },
      }),
      providesTags: ["ADMIN_PAYMENT"],
    }),

    /** Deactivates a seeker or provider account. */
    deactivateUser: builder.mutation<ApiResponse<unknown>, string>({
      query: (userId) => ({
        url: `/admin/users/${userId}/deactivate`,
        method: "PATCH",
      }),
      invalidatesTags: ["ADMIN_USER", "ADMIN_DASHBOARD"],
    }),

    /** Reactivates a seeker or provider account. */
    reactivateUser: builder.mutation<ApiResponse<unknown>, string>({
      query: (userId) => ({
        url: `/admin/users/${userId}/reactivate`,
        method: "PATCH",
      }),
      invalidatesTags: ["ADMIN_USER", "ADMIN_DASHBOARD"],
    }),
  }),
});

export const {
  useGetAdminDashboardSummaryQuery,
  useGetAdminRevenueChartQuery,
  useGetAdminJobsChartQuery,
  useGetAuditLogsInfiniteQuery,
  useGetAdminSeekersQuery,
  useGetAdminSeekerDetailQuery,
  useGetAdminProvidersQuery,
  useGetAdminProviderDetailQuery,
  useGetVerificationSubmissionsQuery,
  useGetVerificationDetailsQuery,
  useUpdateVerificationStepMutation,
  useGetCertificationsQuery,
  useGetAdminPaymentSummaryQuery,
  useGetAdminPaymentsQuery,
  useGetProviderCertificationsQuery,
  useGetCertificationDetailsQuery,
  useUpdateCertificationStatusMutation,
  useDeactivateUserMutation,
  useReactivateUserMutation,
} = adminApi;
