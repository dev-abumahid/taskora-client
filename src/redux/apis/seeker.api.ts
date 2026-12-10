import type { ApiResponse } from "@/types/global.types";
import type {
  T_accept_job_contract_body,
  T_cancel_preview,
  T_cancel_subscription,
  T_cashback_quote,
  T_contract_pdf,
  T_favourite_provider,
  T_favourite_providers_page,
  T_favourite_providers_query,
  T_job_bids_page,
  T_job_contract,
  T_job_review,
  T_payment_checkout_body,
  T_payment_checkout_data,
  T_payment_counts,
  T_payment_services_page,
  T_payment_tab,
  T_refund_request,
  T_request_counts,
  T_requested_services_page,
  T_requested_services_query,
  T_saved_card,
  T_select_bid_body,
  T_service_detail,
  T_update_job,
} from "@/types/seeker";
import { baseApi } from "../baseApi";
import { FEED_PAGE_SIZE } from "./provider.api";

/** avgRating and the like may arrive as strings ("0"). */
const toNumber = (value: unknown) => Number(value) || 0;
const toStrings = (value: unknown) =>
  Array.isArray(value) ? value.map(String) : [];

const toFavouriteProvider = (
  raw: Record<string, unknown>,
): T_favourite_provider => ({
  id: String(raw.id ?? ""),
  name: String(raw.name ?? ""),
  avatarUrl: String(raw.avatarUrl ?? ""),
  state: String(raw.state ?? ""),
  ratePerHourWeekday:
    raw.ratePerHourWeekday == null ? null : toNumber(raw.ratePerHourWeekday),
  skills: toStrings(raw.skills),
  avgRating: toNumber(raw.avgRating),
  categories: toStrings(raw.categories),
  jobSuccessRate: toNumber(raw.jobSuccessRate),
  isFavourite: raw.isFavourite === true,
});

const seekerApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Services the seeker posted, by status; next page on scroll. */
    getMyRequests: builder.infiniteQuery<
      ApiResponse<T_requested_services_page>,
      T_requested_services_query,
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
        url: "/jobs/my-requests",
        method: "GET",
        params: {
          page: pageParam,
          limit: FEED_PAGE_SIZE,
          sortBy: "createdAt",
          order: "DESC",
          ...queryArg,
        },
      }),
      providesTags: ["MY_REQUEST"],
    }),

    /** Number of requested services in each tab. */
    getMyRequestCounts: builder.query<ApiResponse<T_request_counts>, void>({
      query: () => ({ url: "/jobs/my-requests/counts", method: "GET" }),
      providesTags: ["MY_REQUEST"],
    }),

    /** Review the provider of a completed service; hides "Leave a Review". */
    leaveJobReview: builder.mutation<ApiResponse<unknown>, T_job_review>({
      query: (body) => ({ url: "/reviews", method: "POST", body }),
      invalidatesTags: (_result, _error, { jobId }) => [
        "MY_REQUEST",
        "REVIEW",
        { type: "JOB", id: jobId },
      ],
    }),

    /** One of the seeker's services, with its status rail and actions. */
    getServiceDetail: builder.query<ApiResponse<T_service_detail>, string>({
      query: (jobId) => ({
        url: `/jobs/${encodeURIComponent(jobId)}`,
        method: "GET",
      }),
      providesTags: (_result, _error, jobId) => [{ type: "JOB", id: jobId }],
    }),

    /** Edit a service that has no bids yet (PUT /jobs/{id}). */
    updateJob: builder.mutation<
      ApiResponse<unknown>,
      { jobId: string; body: T_update_job }
    >({
      query: ({ jobId, body }) => ({
        url: `/jobs/${encodeURIComponent(jobId)}`,
        method: "PUT",
        body,
      }),
      invalidatesTags: (_result, _error, { jobId }) => [
        "MY_REQUEST",
        { type: "JOB", id: jobId },
      ],
    }),

    /** Delete a posted service (DELETE /jobs/{id}). */
    deleteJob: builder.mutation<ApiResponse<unknown>, string>({
      query: (jobId) => ({
        url: `/jobs/${encodeURIComponent(jobId)}`,
        method: "DELETE",
      }),
      invalidatesTags: ["MY_REQUEST"],
    }),

    /** Fee and refund for cancelling a short-term service. */
    getCancelPreview: builder.query<ApiResponse<T_cancel_preview>, string>({
      query: (jobId) => ({
        url: `/jobs/${encodeURIComponent(jobId)}/cancel-preview`,
        method: "GET",
      }),
      keepUnusedDataFor: 0,
    }),

    /** Cancel a short-term service (POST /jobs/{id}/cancel). */
    cancelService: builder.mutation<ApiResponse<T_cancel_preview>, string>({
      query: (jobId) => ({
        url: `/jobs/${encodeURIComponent(jobId)}/cancel`,
        method: "POST",
      }),
      invalidatesTags: (_result, _error, jobId) => [
        "MY_REQUEST",
        { type: "JOB", id: jobId },
      ],
    }),

    /** Cancel a long-term service's subscription. */
    cancelSubscription: builder.mutation<
      ApiResponse<unknown>,
      { jobId: string; body: T_cancel_subscription }
    >({
      query: ({ jobId, body }) => ({
        url: `/subscriptions/${encodeURIComponent(jobId)}/cancel`,
        method: "POST",
        body,
      }),
      invalidatesTags: (_result, _error, { jobId }) => [
        "MY_REQUEST",
        { type: "JOB", id: jobId },
      ],
    }),

    /** Ask for a refund on a completed service. */
    requestRefund: builder.mutation<ApiResponse<unknown>, T_refund_request>({
      query: (body) => ({ url: "/jobs/refund-request", method: "POST", body }),
      invalidatesTags: (_result, _error, { jobId }) => [
        "MY_REQUEST",
        { type: "JOB", id: jobId },
      ],
    }),

    /** The signed contract as a base64 PDF. */
    getContractPdf: builder.query<ApiResponse<T_contract_pdf>, string>({
      query: (jobId) => ({
        url: `/jobs/${encodeURIComponent(jobId)}/contract/pdf`,
        method: "GET",
      }),
      keepUnusedDataFor: 0,
    }),

    /** Bids received on one of the seeker's jobs; next page on scroll. */
    getJobBids: builder.infiniteQuery<
      ApiResponse<T_job_bids_page>,
      string,
      number
    >({
      infiniteQueryOptions: {
        initialPageParam: 1,
        getNextPageParam: ({ data }) =>
          data.items.length > 0 && data.page < data.totalPages
            ? data.page + 1
            : undefined,
      },
      query: ({ queryArg: jobId, pageParam }) => ({
        url: `/jobs/${encodeURIComponent(jobId)}/bids`,
        method: "GET",
        params: {
          page: pageParam,
          limit: FEED_PAGE_SIZE,
          sortBy: "createdAt",
          order: "DESC",
        },
      }),
      providesTags: (_result, _error, jobId) => [
        "BID",
        { type: "JOB", id: jobId },
      ],
    }),

    /** Select a winning bid for a job (POST /jobs/{jobId}/select). */
    selectBid: builder.mutation<ApiResponse<unknown>, T_select_bid_body>({
      query: ({ jobId, bidId }) => ({
        url: `/jobs/${encodeURIComponent(jobId)}/select`,
        method: "POST",
        body: { bidId },
      }),
      invalidatesTags: (_result, error, { jobId }) =>
        error ? [] : ["BID", "MY_REQUEST", { type: "JOB", id: jobId }],
    }),

    /** Decline a bid (PATCH /bids/{id}/decline). */
    declineBid: builder.mutation<
      ApiResponse<unknown>,
      { bidId: string; jobId: string }
    >({
      query: ({ bidId }) => ({
        url: `/bids/${encodeURIComponent(bidId)}/decline`,
        method: "PATCH",
      }),
      invalidatesTags: (_result, error, { jobId }) =>
        error ? [] : ["BID", "MY_REQUEST", { type: "JOB", id: jobId }],
    }),

    /** Cashback eligibility & max discount quote for a job. */
    getCashbackQuote: builder.query<ApiResponse<T_cashback_quote>, string>({
      query: (jobId) => ({
        url: "/wallet/cashback/quote",
        method: "GET",
        params: { jobId },
      }),
      keepUnusedDataFor: 0,
    }),

    /** Create / accept a long-term contract for a job (POST /jobs/{id}/contract). */
    createJobContract: builder.mutation<
      ApiResponse<unknown>,
      T_accept_job_contract_body
    >({
      query: ({ jobId, ...body }) => ({
        url: `/jobs/${encodeURIComponent(jobId)}/contract`,
        method: "POST",
        body,
      }),
      invalidatesTags: (_result, error, { jobId }) =>
        error ? [] : ["MY_REQUEST", "BID", { type: "JOB", id: jobId }],
    }),

    /** Initialize Stripe checkout for a job (POST /payments/{jobId}/checkout). */
    createPaymentCheckout: builder.mutation<
      ApiResponse<T_payment_checkout_data>,
      T_payment_checkout_body
    >({
      query: ({ jobId, applyCashback, useMaxCashback }) => ({
        url: `/payments/${encodeURIComponent(jobId)}/checkout`,
        method: "POST",
        body:
          applyCashback && applyCashback > 0
            ? { applyCashback, useMaxCashback: Boolean(useMaxCashback) }
            : {},
      }),
    }),

    /** The seeker's services with their payment, by payment tab; next page on scroll. */
    getMyPayments: builder.infiniteQuery<
      ApiResponse<T_payment_services_page>,
      T_payment_tab,
      number
    >({
      infiniteQueryOptions: {
        initialPageParam: 1,
        getNextPageParam: ({ data }) =>
          data.items.length > 0 && data.page < data.totalPages
            ? data.page + 1
            : undefined,
      },
      query: ({ queryArg: paymentStatus, pageParam }) => ({
        url: "/jobs/my-request-payments",
        method: "GET",
        params: {
          page: pageParam,
          limit: FEED_PAGE_SIZE,
          sortBy: "createdAt",
          order: "DESC",
          paymentStatus,
        },
      }),
      providesTags: ["MY_REQUEST"],
    }),

    /** Number of payments in each tab. */
    getMyPaymentCounts: builder.query<ApiResponse<T_payment_counts>, void>({
      query: () => ({
        url: "/jobs/my-request-payments/counts",
        method: "GET",
      }),
      providesTags: ["MY_REQUEST"],
    }),

    /** A long-term job's contract, for its deposit (GET /jobs/{id}/contract). */
    getJobContract: builder.query<ApiResponse<T_job_contract>, string>({
      query: (jobId) => ({
        url: `/jobs/${encodeURIComponent(jobId)}/contract`,
        method: "GET",
      }),
      providesTags: (_result, _error, jobId) => [{ type: "JOB", id: jobId }],
    }),

    /** Providers the seeker saved; next page on scroll. */
    getFavouriteProviders: builder.infiniteQuery<
      ApiResponse<T_favourite_providers_page>,
      T_favourite_providers_query,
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
        url: "/providers/favourites",
        method: "GET",
        params: {
          page: pageParam,
          limit: FEED_PAGE_SIZE,
          sortBy: "price_desc",
          order: "DESC",
          ...queryArg,
        },
      }),
      transformResponse: (
        response: ApiResponse<
          Omit<T_favourite_providers_page, "items"> & {
            items?: Record<string, unknown>[];
          }
        >,
      ) => ({
        ...response,
        data: {
          ...response.data,
          items: (response.data?.items ?? []).map(toFavouriteProvider),
        },
      }),
      providesTags: ["FAVORITE"],
    }),

    /** Save a provider to favourites (POST /providers/{id}/favourite). */
    addFavouriteProvider: builder.mutation<ApiResponse<unknown>, string>({
      query: (providerId) => ({
        url: `/providers/${encodeURIComponent(providerId)}/favourite`,
        method: "POST",
      }),
      invalidatesTags: (_result, error) => (error ? [] : ["FAVORITE"]),
    }),

    /** Remove a provider from favourites (DELETE /providers/{id}/favourite). */
    removeFavouriteProvider: builder.mutation<ApiResponse<unknown>, string>({
      query: (providerId) => ({
        url: `/providers/${encodeURIComponent(providerId)}/favourite`,
        method: "DELETE",
      }),
      invalidatesTags: (_result, error) => (error ? [] : ["FAVORITE"]),
    }),

    /** The seeker's saved cards. */
    getSavedCards: builder.query<T_saved_card[], void>({
      query: () => ({ url: "/payments/cards", method: "GET" }),
      transformResponse: (response: ApiResponse<Record<string, unknown>[]>) =>
        (response.data ?? []).map((card) => ({
          cardId: String(card.card_id ?? ""),
          brand: String(card.card_brand ?? "Card"),
          last4: String(card.last4 ?? "****"),
          expires: String(card.expires ?? "??/??"),
          isDefault: card.is_default_card === true,
        })),
      providesTags: ["CARD"],
    }),

    /** Stripe page for adding a card (POST /payments/cards/add). */
    addCardSession: builder.mutation<string, void>({
      query: () => ({ url: "/payments/cards/add", method: "POST" }),
      transformResponse: (response: ApiResponse<{ checkout_url?: string }>) =>
        response.data?.checkout_url ?? "",
    }),

    /** Make a card the default (PATCH /payments/cards/{id}/default). */
    setDefaultCard: builder.mutation<ApiResponse<unknown>, string>({
      query: (cardId) => ({
        url: `/payments/cards/${encodeURIComponent(cardId)}/default`,
        method: "PATCH",
        body: { is_default: true },
      }),
      invalidatesTags: (_result, error) => (error ? [] : ["CARD"]),
    }),

    /** Remove a saved card (DELETE /payments/cards/{id}). */
    deleteCard: builder.mutation<ApiResponse<unknown>, string>({
      query: (cardId) => ({
        url: `/payments/cards/${encodeURIComponent(cardId)}`,
        method: "DELETE",
      }),
      invalidatesTags: (_result, error) => (error ? [] : ["CARD"]),
    }),
  }),
});

export const {
  useGetMyRequestsInfiniteQuery,
  useGetMyRequestCountsQuery,
  useLeaveJobReviewMutation,
  useGetServiceDetailQuery,
  useUpdateJobMutation,
  useDeleteJobMutation,
  useGetCancelPreviewQuery,
  useCancelServiceMutation,
  useCancelSubscriptionMutation,
  useRequestRefundMutation,
  useLazyGetContractPdfQuery,
  useGetJobBidsInfiniteQuery,
  useSelectBidMutation,
  useDeclineBidMutation,
  useGetCashbackQuoteQuery,
  useCreateJobContractMutation,
  useCreatePaymentCheckoutMutation,
  useGetMyPaymentsInfiniteQuery,
  useGetMyPaymentCountsQuery,
  useLazyGetJobContractQuery,
  useGetFavouriteProvidersInfiniteQuery,
  useAddFavouriteProviderMutation,
  useRemoveFavouriteProviderMutation,
  useGetSavedCardsQuery,
  useAddCardSessionMutation,
  useSetDefaultCardMutation,
  useDeleteCardMutation,
} = seekerApi;
