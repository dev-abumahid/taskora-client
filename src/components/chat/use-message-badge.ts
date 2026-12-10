import {
  MESSAGE_BADGE_EVENT,
  NEW_MESSAGE_EVENT,
  acquireChatSocket,
  releaseChatSocket,
} from "@/lib/chat-socket";
import {
  chatApi,
  refreshChatList,
  useGetChatUnreadCountQuery,
} from "@/redux/apis/chat.api";
import { useAppDispatch, useAppSelector } from "@/redux/hooks";
import { useEffect } from "react";

/**
 * Unread direct messages for the header icon: loaded from the API, then
 * kept live by the socket's `message.badge` event (badgeProvider in Flutter).
 */
export function useMessageBadge() {
  const dispatch = useAppDispatch();
  const token = useAppSelector((state) => state.auth.accessToken);
  const { data: count = 0 } = useGetChatUnreadCountQuery("direct", {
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
        chatApi.util.upsertQueryData("getChatUnreadCount", "direct", next),
      );
    };
    // A new message changes the dropdown's previews.
    const onMessage = () => dispatch(refreshChatList("direct"));

    socket.on(MESSAGE_BADGE_EVENT, onBadge);
    socket.on(NEW_MESSAGE_EVENT.direct, onMessage);
    return () => {
      socket.off(MESSAGE_BADGE_EVENT, onBadge);
      socket.off(NEW_MESSAGE_EVENT.direct, onMessage);
      releaseChatSocket(socket);
    };
  }, [token, dispatch]);

  return count;
}
