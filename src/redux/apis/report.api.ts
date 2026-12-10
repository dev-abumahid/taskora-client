import type {
  T_reportable_user,
  T_submit_report_request,
} from "@/types/report";
import { baseApi } from "../baseApi";

type Json = Record<string, unknown>;

const obj = (v: unknown): Json =>
  v && typeof v === "object" && !Array.isArray(v) ? (v as Json) : {};
const str = (v: unknown) =>
  typeof v === "string" || typeof v === "number" ? String(v) : "";

export type T_reportable_users_query = {
  page?: number;
  limit?: number;
  sortBy?: string;
  order?: "ASC" | "DESC";
};

const reportApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** List of users the signed-in user can report (GET /reports/reportable-users). */
    getReportableUsers: builder.query<
      T_reportable_user[],
      T_reportable_users_query | void
    >({
      query: (params) => ({
        url: "/reports/reportable-users",
        method: "GET",
        params: {
          page: 1,
          limit: 20,
          sortBy: "createdAt",
          order: "DESC",
          ...params,
        },
      }),
      transformResponse: (res: unknown) => {
        const body = obj(res);
        const list = Array.isArray(body.data)
          ? (body.data as Json[])
          : Array.isArray(res)
            ? (res as Json[])
            : [];
        return list
          .map((item) => ({
            label: str(item.label),
            value: str(item.value),
          }))
          .filter((item) => Boolean(item.label) && Boolean(item.value));
      },
    }),

    /** Submit a confidential report (POST /reports). */
    submitReport: builder.mutation<string, T_submit_report_request>({
      query: (body) => ({
        url: "/reports",
        method: "POST",
        body,
      }),
      transformResponse: (res: unknown) =>
        str(obj(res).message) || "Report submitted successfully!",
    }),
  }),
});

export const { useGetReportableUsersQuery, useSubmitReportMutation } =
  reportApi;
