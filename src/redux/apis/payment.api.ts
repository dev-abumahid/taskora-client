import type {
  T_payment,
  T_payment_status,
  T_payment_summary,
  T_payments_page,
} from "@/types/payment";
import { baseApi } from "../baseApi";

/** Page size the Flutter app used for payments. */
export const PAYMENT_PAGE_SIZE = 20;

type Json = Record<string, unknown>;

/** Some responses wrap the payload in `data`, some don't. */
const payloadOf = (response: unknown): Json => {
  const body = (response ?? {}) as Json;
  return body.data && typeof body.data === "object" && !Array.isArray(body.data)
    ? (body.data as Json)
    : body;
};
const num = (value: unknown) => Number(value) || 0;
const str = (value: unknown) => (typeof value === "string" ? value : "");

const toPayment = (raw: Json): T_payment => ({
  id: str(raw.id),
  jobId: str(raw.jobId),
  jobTitle: str(raw.jobTitle),
  clientName: str(raw.clientName),
  amount: num(raw.amount),
  currency: str(raw.currency) || "AUD",
  status: str(raw.status),
  invoiceUrl: str(raw.invoiceUrl) || null,
  createdAt: str(raw.createdAt),
});

const paymentApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Total earnings / pending / refunded. */
    getPaymentSummary: builder.query<T_payment_summary, void>({
      query: () => ({ url: "/payments/provider/summary", method: "GET" }),
      transformResponse: (response: unknown) => {
        const data = payloadOf(response);
        return {
          totalEarnings: num(data.totalEarnings),
          totalPending: num(data.totalPending),
          totalRefunded: num(data.totalRefunded),
          currency: str(data.currency) || "AUD",
        };
      },
      providesTags: ["PAYMENT"],
    }),

    /** Payments with one status; next page on scroll. */
    getPayments: builder.infiniteQuery<
      T_payments_page,
      { status: T_payment_status },
      number
    >({
      infiniteQueryOptions: {
        initialPageParam: 1,
        // Like the Flutter app: a full page means there may be more.
        getNextPageParam: (last) =>
          last.items.length >= PAYMENT_PAGE_SIZE ? last.page + 1 : undefined,
      },
      query: ({ queryArg, pageParam }) => ({
        url: "/payments/provider/list",
        method: "GET",
        params: {
          page: pageParam,
          limit: PAYMENT_PAGE_SIZE,
          status: queryArg.status,
        },
      }),
      transformResponse: (response: unknown, _meta, { pageParam }) => {
        const data = payloadOf(response);
        const items = Array.isArray(data.items) ? (data.items as Json[]) : [];
        return {
          items: items.map(toPayment),
          page: num(data.page) || pageParam,
          totalPages: num(data.totalPages) || 1,
        };
      },
      providesTags: ["PAYMENT"],
    }),
  }),
});

export const { useGetPaymentSummaryQuery, useGetPaymentsInfiniteQuery } =
  paymentApi;
