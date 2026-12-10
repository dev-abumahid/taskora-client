import {
  NOTIFICATION_BADGE_EVENT,
  acquireChatSocket,
  releaseChatSocket,
} from "@/lib/chat-socket";
import {
  notificationApi,
  useGetNotificationUnreadCountQuery,
} from "@/redux/apis/notification.api";
import { useAppDispatch, useAppSelector } from "@/redux/hooks";
import { useEffect } from "react";

/**
 * Unread notifications for the header bell: loaded from the API, then kept
 * live by the socket's `notification.badge` event, which also refreshes the
 * list so new notifications show up.
 */
export function useNotificationBadge() {
  const dispatch = useAppDispatch();
  const token = useAppSelector((state) => state.auth.accessToken);
  const { data: count = 0 } = useGetNotificationUnreadCountQuery(undefined, {
    skip: !token,
  });

  useEffect(() => {
    if (!token) return;
    const socket = acquireChatSocket(token);
    if (!socket) return;

    const onBadge = (payload: unknown) => {
      const next = (payload as { count?: unknown } | null)?.count;
      if (typeof next !== "number") return;
      dispatch(
        notificationApi.util.upsertQueryData(
          "getNotificationUnreadCount",
          undefined,
          next,
        ),
      );
      dispatch(
        notificationApi.util.invalidateTags([
          { type: "NOTIFICATION", id: "LIST" },
        ]),
      );
    };

    socket.on(NOTIFICATION_BADGE_EVENT, onBadge);
    return () => {
      socket.off(NOTIFICATION_BADGE_EVENT, onBadge);
      releaseChatSocket(socket);
    };
  }, [token, dispatch]);

  return count;
}
