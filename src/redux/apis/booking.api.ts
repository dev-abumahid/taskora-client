import type {
  T_booking,
  T_booking_raw,
  T_booking_status,
  T_bookings_page,
} from "@/types/booking";
import { baseApi } from "../baseApi";
import { FEED_PAGE_SIZE } from "./provider.api";

/** The list has come back as a bare list, `data: [...]`, `data.items` or `data.bookings`. */
function rawItems(body: unknown): T_booking_raw[] {
  if (Array.isArray(body)) return body;
  if (!body || typeof body !== "object") return [];
  const { data, items, bookings } = body as Record<string, unknown>;
  if (Array.isArray(data)) return data;
  if (data && typeof data === "object") {
    const inner = data as Record<string, unknown>;
    const list = inner.items ?? inner.bookings;
    return Array.isArray(list) ? list : [];
  }
  const list = items ?? bookings;
  return Array.isArray(list) ? list : [];
}

function toMonths(value: T_booking_raw["durationMonths"]) {
  if (value === null || value === undefined) return undefined;
  if (typeof value === "object") return value.months;
  const months = Number.parseInt(String(value), 10);
  return Number.isNaN(months) ? undefined : months;
}

/** Same parsing as BookingListItem.fromJson in the Flutter app. */
function toBooking(raw: T_booking_raw): T_booking {
  const category = raw.category;
  return {
    id: String(raw.id ?? ""),
    jobId: raw.jobId === undefined ? undefined : String(raw.jobId),
    clientName: raw.clientName,
    categoryName:
      typeof category === "string"
        ? category || undefined
        : (category?.name ?? undefined),
    engagement: raw.engagement ?? "single",
    durationMonths: toMonths(raw.durationMonths),
    status: raw.status ?? "posted",
    createdAt: raw.createdAt,
  };
}

const bookingApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** The provider's bookings, optionally for one status; next page on scroll. */
    getMyBookings: builder.infiniteQuery<
      T_bookings_page,
      T_booking_status | undefined,
      number
    >({
      infiniteQueryOptions: {
        initialPageParam: 1,
        // A short page means there is nothing more to load.
        getNextPageParam: (lastPage, _allPages, lastPageParam) =>
          lastPage.items.length >= FEED_PAGE_SIZE
            ? lastPageParam + 1
            : undefined,
      },
      query: ({ queryArg: status, pageParam }) => ({
        url: "/bookings/my",
        method: "GET",
        params: {
          page: pageParam,
          limit: FEED_PAGE_SIZE,
          ...(status ? { status } : {}),
        },
      }),
      transformResponse: (body: unknown) => ({
        items: rawItems(body).map(toBooking),
      }),
      providesTags: ["BOOKING"],
    }),
  }),
});

export const { useGetMyBookingsInfiniteQuery } = bookingApi;
