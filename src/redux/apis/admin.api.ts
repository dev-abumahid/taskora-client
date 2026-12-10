import type {
  T_admin_dashboard_summary,
  T_admin_jobs_chart,
  T_admin_provider_detail,
  T_admin_providers_page,
  T_admin_revenue_chart,
  T_admin_seeker_detail,
  T_admin_seekers_page,
  T_admin_users_query,
  T_audit_logs_page,
} from "@/types/admin";
import type { ApiResponse } from "@/types/global.types";
import { baseApi } from "../baseApi";

/** Same page size as the Flutter admin app. */
export const AUDIT_LOG_PAGE_SIZE = 30;
export const ADMIN_USERS_PAGE_SIZE = 30;

/** Query string shared by the seeker and provider lists. */
const userListParams = ({ page, search, isActive }: T_admin_users_query) => ({
  page,
  limit: ADMIN_USERS_PAGE_SIZE,
  sortBy: "createdAt",
  order: "DESC",
  ...(search ? { search } : {}),
  ...(isActive === undefined ? {} : { isActive }),
});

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
  useDeactivateUserMutation,
  useReactivateUserMutation,
} = adminApi;
