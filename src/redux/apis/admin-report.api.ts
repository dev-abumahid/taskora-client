import type {
  T_admin_report_detail,
  T_admin_reports_page,
  T_admin_reports_query,
} from "@/types/admin-report";
import { baseApi } from "../baseApi";
import {
  toAdminReportDetail,
  toAdminReportsPage,
} from "./admin-report-normalize";

export const ADMIN_REPORTS_PAGE_SIZE = 30;

type Envelope = { data?: unknown };
type ActionArgs = { id: string; message: string };

/** A decision changes the report, both tabs and the user's account. */
const decisionTags = (id: string) => [
  { type: "ADMIN_REPORT" as const, id },
  { type: "ADMIN_REPORT" as const, id: "LIST" },
];

const adminReportApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Reports under a status (pending / processed), newest first. */
    getAdminReports: builder.query<T_admin_reports_page, T_admin_reports_query>(
      {
        query: ({ page, status, month }) => ({
          url: "/admin/reports",
          method: "GET",
          params: {
            page,
            limit: ADMIN_REPORTS_PAGE_SIZE,
            sortBy: "createdAt",
            order: "DESC",
            status,
            ...(month ? { month } : {}),
          },
        }),
        transformResponse: (response: Envelope, _meta, { page }) =>
          toAdminReportsPage(response.data, page),
        providesTags: [{ type: "ADMIN_REPORT", id: "LIST" }],
      },
    ),

    getAdminReport: builder.query<T_admin_report_detail, string>({
      query: (id) => ({ url: `/admin/reports/${id}`, method: "GET" }),
      transformResponse: (response: Envelope) =>
        toAdminReportDetail(response.data),
      providesTags: (_result, _error, id) => [{ type: "ADMIN_REPORT", id }],
    }),

    /** Rejects a report (PATCH status "dismissed" with the reason). */
    dismissReport: builder.mutation<void, ActionArgs>({
      query: ({ id, message }) => ({
        url: `/admin/reports/${id}`,
        method: "PATCH",
        body: { status: "dismissed", dismissedReason: message },
      }),
      invalidatesTags: (_result, _error, { id }) => decisionTags(id),
    }),

    /** Warns the reported user; this opens a warning thread. */
    warnReportedUser: builder.mutation<void, ActionArgs>({
      query: ({ id, message }) => ({
        url: `/admin/reports/${id}/warn`,
        method: "POST",
        body: { warningMessage: message },
      }),
      invalidatesTags: (_result, _error, { id }) => [
        ...decisionTags(id),
        { type: "CHAT", id: "warning" },
      ],
    }),

    suspendReportedUser: builder.mutation<void, ActionArgs>({
      query: ({ id, message }) => ({
        url: `/admin/reports/${id}/suspend`,
        method: "POST",
        body: { suspensionReason: message },
      }),
      invalidatesTags: (_result, _error, { id }) => [
        ...decisionTags(id),
        "ADMIN_USER",
      ],
    }),
  }),
});

export const {
  useGetAdminReportsQuery,
  useGetAdminReportQuery,
  useDismissReportMutation,
  useWarnReportedUserMutation,
  useSuspendReportedUserMutation,
} = adminReportApi;
