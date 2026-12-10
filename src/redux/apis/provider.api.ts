import type { ApiResponse } from "@/types/global.types";
import type {
  T_feed_page,
  T_feed_query,
  T_job_detail,
  T_job_status_update,
  T_my_services_page,
  T_my_services_query,
  T_service_counts,
} from "@/types/provider";
import type { Job } from "@/types/service";
import { baseApi } from "../baseApi";

/** Items per page; same as AppConstants.defaultLimitSize in Flutter. */
export const FEED_PAGE_SIZE = 30;

/**
 * The feed has come back as a bare list, `{ data: [...] }` or
 * `{ data: { items: [...] } }`; the Flutter app accepted all three.
 */
function feedItems(raw: unknown): Job[] {
  if (Array.isArray(raw)) return raw as Job[];
  if (!raw || typeof raw !== "object") return [];
  const { data, items } = raw as { data?: unknown; items?: unknown };
  if (Array.isArray(data)) return data as Job[];
  if (data && typeof data === "object") {
    const nested = (data as { items?: unknown }).items;
    if (Array.isArray(nested)) return nested as Job[];
  }
  return Array.isArray(items) ? (items as Job[]) : [];
}

const providerApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Open jobs a provider can bid on; loads the next page on scroll. */
    getProviderFeed: builder.infiniteQuery<T_feed_page, T_feed_query, number>({
      infiniteQueryOptions: {
        initialPageParam: 1,
        // A short page means there is nothing more to load.
        getNextPageParam: (lastPage, _allPages, lastPageParam) =>
          lastPage.items.length >= FEED_PAGE_SIZE
            ? lastPageParam + 1
            : undefined,
      },
      query: ({ queryArg, pageParam }) => ({
        url: "/jobs/feed",
        method: "GET",
        params: {
          page: pageParam,
          limit: FEED_PAGE_SIZE,
          sortBy: "createdAt",
          order: "DESC",
          ...queryArg,
        },
      }),
      transformResponse: (raw: unknown) => ({ items: feedItems(raw) }),
      providesTags: ["PROVIDER_FEED"],
    }),

    /** Jobs the provider was hired for, by status; next page on scroll. */
    getMyServices: builder.infiniteQuery<
      ApiResponse<T_my_services_page>,
      T_my_services_query,
      number
    >({
      infiniteQueryOptions: {
        initialPageParam: 1,
        getNextPageParam: ({ data }) =>
          data.items.length > 0 && data.page < data.totalPages
            ? data.page + 1
            : undefined,
      },
      query: ({ queryArg, pageParam }) => ({
        url: "/jobs/my-services",
        method: "GET",
        params: {
          page: pageParam,
          limit: FEED_PAGE_SIZE,
          sortBy: "createdAt",
          order: "DESC",
          ...queryArg,
        },
      }),
      providesTags: ["MY_SERVICE"],
    }),

    /** One job's details, including the provider's own bid on it. */
    getJobDetail: builder.query<ApiResponse<T_job_detail>, string>({
      query: (jobId) => ({
        url: `/jobs/${encodeURIComponent(jobId)}`,
        method: "GET",
      }),
      providesTags: (_result, _error, jobId) => [{ type: "JOB", id: jobId }],
    }),

    /** Profile completeness; chat needs `profile === "completed"`. */
    getProfileCompleteness: builder.query<
      ApiResponse<{ profile?: string; completed?: boolean }>,
      void
    >({
      query: () => ({ url: "/me/profile-completeness", method: "GET" }),
      providesTags: ["ME"],
    }),

    /** Number of services in each tab. */
    getMyServiceCounts: builder.query<ApiResponse<T_service_counts>, void>({
      query: () => ({ url: "/jobs/my-services/counts", method: "GET" }),
      providesTags: ["MY_SERVICE"],
    }),

    /** "Mark as In Progress" / "Mark as Completed"; refreshes lists and counts. */
    updateJobStatus: builder.mutation<
      ApiResponse<unknown>,
      T_job_status_update
    >({
      query: ({ jobId, status }) => ({
        url: `/jobs/${encodeURIComponent(jobId)}/status`,
        method: "PATCH",
        body: { status },
      }),
      invalidatesTags: ["MY_SERVICE"],
    }),
  }),
});

export const {
  useGetProviderFeedInfiniteQuery,
  useGetJobDetailQuery,
  useGetProfileCompletenessQuery,
  useGetMyServicesInfiniteQuery,
  useGetMyServiceCountsQuery,
  useUpdateJobStatusMutation,
} = providerApi;
