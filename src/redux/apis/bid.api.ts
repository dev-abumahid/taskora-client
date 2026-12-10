import type {
  T_bid_body,
  T_bid_counts,
  T_my_bids_page,
  T_my_bids_query,
} from "@/types/provider";
import type { ApiResponse } from "@/types/global.types";
import { baseApi } from "../baseApi";
import { FEED_PAGE_SIZE } from "./provider.api";

const bidApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** The provider's own bids for one status; next page on scroll. */
    getMyBids: builder.infiniteQuery<
      ApiResponse<T_my_bids_page>,
      T_my_bids_query,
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
        url: "/bids/my",
        method: "GET",
        params: {
          page: pageParam,
          limit: FEED_PAGE_SIZE,
          sortBy: "createdAt",
          order: "DESC",
          ...queryArg,
        },
      }),
      providesTags: ["BID"],
    }),

    /** Number of bids in each tab. */
    getMyBidCounts: builder.query<ApiResponse<T_bid_counts>, void>({
      query: () => ({ url: "/bids/my/counts", method: "GET" }),
      providesTags: ["BID"],
    }),

    /** "Submit Bid" on a job (POST /jobs/{id}/bids). */
    submitBid: builder.mutation<
      ApiResponse<unknown>,
      T_bid_body & { jobId: string }
    >({
      query: ({ jobId, ...body }) => ({
        url: `/jobs/${encodeURIComponent(jobId)}/bids`,
        method: "POST",
        body,
      }),
      invalidatesTags: (_result, error, { jobId }) =>
        error ? [] : ["BID", { type: "JOB", id: jobId }],
    }),

    /** "Update Bid" on the provider's existing bid (PATCH /bids/{id}). */
    updateBid: builder.mutation<
      ApiResponse<unknown>,
      T_bid_body & { bidId: string; jobId: string }
    >({
      query: ({ bidId, price, message }) => ({
        url: `/bids/${encodeURIComponent(bidId)}`,
        method: "PATCH",
        body: { price, message },
      }),
      invalidatesTags: (_result, error, { jobId }) =>
        error ? [] : ["BID", { type: "JOB", id: jobId }],
    }),
  }),
});

export const {
  useGetMyBidsInfiniteQuery,
  useGetMyBidCountsQuery,
  useSubmitBidMutation,
  useUpdateBidMutation,
} = bidApi;
