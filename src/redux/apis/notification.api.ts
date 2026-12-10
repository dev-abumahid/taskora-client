import type { ApiResponse } from "@/types/global.types";
import type {
  T_notification,
  T_notifications_page,
} from "@/types/notification";
import { baseApi } from "../baseApi";
import { FEED_PAGE_SIZE } from "./provider.api";

type NotificationRaw = Partial<T_notification> & { message?: string };

const toNotification = (raw: NotificationRaw): T_notification => ({
  id: raw.id ?? "",
  title: raw.title ?? "",
  body: raw.body ?? raw.message ?? "",
  type: raw.type ?? "",
  data: raw.data ?? null,
  readAt: raw.readAt ?? null,
  sentAt: raw.sentAt ?? null,
  createdAt: raw.createdAt ?? null,
});

export const notificationApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** The user's notifications, newest first; next page on scroll. */
    getNotifications: builder.infiniteQuery<
      ApiResponse<T_notifications_page>,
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
        url: "/notifications",
        method: "GET",
        params: { page: pageParam, limit: FEED_PAGE_SIZE },
      }),
      transformResponse: (response: ApiResponse<T_notifications_page>) => ({
        ...response,
        data: {
          ...response.data,
          items: (response.data?.items ?? []).map(toNotification),
        },
      }),
      providesTags: [{ type: "NOTIFICATION", id: "LIST" }],
    }),

    /** Unread notifications, for badges. */
    getNotificationUnreadCount: builder.query<number, void>({
      query: () => ({ url: "/notifications/unread-count", method: "GET" }),
      transformResponse: (response: { data?: { count?: number } }) =>
        response.data?.count ?? 0,
      providesTags: [{ type: "NOTIFICATION", id: "COUNT" }],
    }),

    /** Marks one notification read; updates the list straight away. */
    markNotificationRead: builder.mutation<void, string>({
      query: (id) => ({
        url: `/notifications/${encodeURIComponent(id)}/read`,
        method: "PATCH",
      }),
      onQueryStarted: (id, { dispatch, queryFulfilled }) =>
        markReadInCache(dispatch, queryFulfilled, (item) => item.id === id),
    }),

    /** Marks every notification read. */
    markAllNotificationsRead: builder.mutation<void, void>({
      query: () => ({ url: "/notifications/read-all", method: "PATCH" }),
      onQueryStarted: (_arg, { dispatch, queryFulfilled }) =>
        markReadInCache(dispatch, queryFulfilled, () => true),
    }),
  }),
});

/**
 * Optimistically sets `readAt` on matching cached notifications; undoes it
 * if the request fails, and refreshes the unread count either way.
 */
async function markReadInCache(
  dispatch: (action: unknown) => unknown,
  queryFulfilled: Promise<unknown>,
  matches: (item: T_notification) => boolean,
) {
  const now = new Date().toISOString();
  const patch = dispatch(
    notificationApi.util.updateQueryData(
      "getNotifications",
      undefined,
      (draft) => {
        for (const page of draft.pages) {
          for (const item of page.data.items) {
            if (!item.readAt && matches(item)) item.readAt = now;
          }
        }
      },
    ),
  ) as { undo: () => void };
  try {
    await queryFulfilled;
  } catch {
    patch.undo();
  } finally {
    dispatch(
      notificationApi.util.invalidateTags([
        { type: "NOTIFICATION", id: "COUNT" },
      ]),
    );
  }
}

export const {
  useGetNotificationsInfiniteQuery,
  useGetNotificationUnreadCountQuery,
  useMarkNotificationReadMutation,
  useMarkAllNotificationsReadMutation,
} = notificationApi;
