import type {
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
  }),
});

export const { useGetMyBidsInfiniteQuery, useGetMyBidCountsQuery } = bidApi;
