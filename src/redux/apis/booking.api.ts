import type {
  T_booking,
  T_booking_detail,
  T_booking_detail_raw,
  T_booking_photo_raw,
  T_booking_raw,
  T_booking_status,
  T_booking_status_action,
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
    providerName: raw.providerName,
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

function toPhotoUrls(photos: T_booking_detail_raw["photos"]): string[] {
  if (!Array.isArray(photos)) return [];
  return photos
    .map((photo: T_booking_photo_raw) => {
      if (typeof photo === "string") return photo;
      return (
        photo.url ??
        photo.fileUrl ??
        photo.blobUrl ??
        photo.photoUrl ??
        photo.imageUrl ??
        photo.path ??
        photo.src ??
        ""
      );
    })
    .filter((url): url is string => Boolean(url));
}

function unwrapData<T>(body: unknown): T {
  if (body && typeof body === "object" && "data" in body) {
    const inner = (body as { data?: unknown }).data;
    if (inner && typeof inner === "object") return inner as T;
  }
  return body as T;
}

/** Same parsing as BookingDetail.fromJson in the Flutter app. */
function toBookingDetail(body: unknown): T_booking_detail {
  const raw = unwrapData<T_booking_detail_raw>(body);
  const category = raw.category;
  const duration = raw.durationMonths;
  const location = raw.locationText;
  const avatar = raw.clientAvatarUrl;
  const providerAvatar = raw.providerAvatarUrl;
  const rawClientId =
    raw.clientId ??
    raw.seekerId ??
    raw.userId ??
    raw.client?.id ??
    raw.client?._id;

  return {
    id: String(raw.id ?? ""),
    description: raw.description ?? undefined,
    categoryName:
      typeof category === "string"
        ? category || undefined
        : (category?.name ?? category?.title ?? undefined),
    engagement: raw.engagement ?? "single",
    durationMonths: toMonths(duration),
    durationFrom:
      duration && typeof duration === "object" ? duration.from : undefined,
    durationDays:
      duration && typeof duration === "object" ? duration.days : undefined,
    locationText:
      typeof location === "string"
        ? location
        : (location?.text ?? location?.display ?? undefined),
    status: raw.status ?? "posted",
    photoUrls: toPhotoUrls(raw.photos),
    clientName: raw.clientName ?? undefined,
    clientAvatarUrl:
      typeof avatar === "string" ? avatar : (avatar?.url ?? undefined),
    clientId:
      rawClientId !== undefined && rawClientId !== null
        ? String(rawClientId)
        : undefined,
    providerName: raw.providerName ?? undefined,
    providerAvatarUrl:
      typeof providerAvatar === "string"
        ? providerAvatar
        : (providerAvatar?.url ?? undefined),
    providerId:
      raw.providerId !== undefined && raw.providerId !== null
        ? String(raw.providerId)
        : undefined,
    conversationId:
      raw.conversationId !== undefined && raw.conversationId !== null
        ? String(raw.conversationId)
        : undefined,
    createdAt: raw.createdAt ?? undefined,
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

    /** Single booking details for the modal (GET /bookings/{id}). */
    getBookingById: builder.query<T_booking_detail, string>({
      query: (id) => ({
        url: `/bookings/my/${encodeURIComponent(id)}`,
        method: "GET",
      }),
      transformResponse: toBookingDetail,
      providesTags: (_result, _error, id) => [{ type: "BOOKING", id }],
    }),

    /** Approve ("selected") or reject ("rejected") a booking (PATCH /bookings/{id}/status). */
    updateBookingStatus: builder.mutation<
      unknown,
      { id: string; status: T_booking_status_action }
    >({
      query: ({ id, status }) => ({
        url: `/bookings/${encodeURIComponent(id)}/status`,
        method: "PATCH",
        body: { status },
      }),
      invalidatesTags: (_result, error, { id }) =>
        error ? [] : ["BOOKING", { type: "BOOKING", id }],
    }),
  }),
});

export const {
  useGetMyBookingsInfiniteQuery,
  useGetBookingByIdQuery,
  useUpdateBookingStatusMutation,
} = bookingApi;
