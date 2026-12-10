import { toChatMessage } from "@/lib/chat-normalize";
import {
  NEW_MESSAGE_EVENT,
  acquireChatSocket,
  joinChatRoom,
  leaveChatRoom,
  releaseChatSocket,
  roomIdOf,
} from "@/lib/chat-socket";
import {
  addChatMessage,
  refreshChatList,
  useMarkChatReadMutation,
} from "@/redux/apis/chat.api";
import { useAppDispatch, useAppSelector } from "@/redux/hooks";
import type { T_chat_kind, T_chat_ref } from "@/types/chat";
import { useEffect, useRef } from "react";
import type { Socket } from "socket.io-client";

const KINDS: T_chat_kind[] = ["direct", "warning", "support"];

/**
 * Live chat: connects while the chat page is open, joins the open
 * conversation's room, and on a new message adds it to the open
 * conversation (marking it read, for users) and refreshes that kind's list.
 */
export function useChatSocket(active: T_chat_ref | null) {
  const dispatch = useAppDispatch();
  const token = useAppSelector((state) => state.auth.accessToken);
  const myId = useAppSelector((state) => state.auth.id);
  const [markRead] = useMarkChatReadMutation();
  const socketRef = useRef<Socket | null>(null);
  const activeRef = useRef(active);
  const myIdRef = useRef(myId);

  useEffect(() => {
    activeRef.current = active;
    myIdRef.current = myId;
  }, [active, myId]);

  // One connection per token, with the message listeners.
  useEffect(() => {
    if (!token) return;
    const socket = acquireChatSocket(token);
    if (!socket) return;
    socketRef.current = socket;

    // (Re)join the open room on every connect, e.g. after a reconnect.
    const rejoin = () => {
      const room = activeRef.current;
      if (room) joinChatRoom(socket, room.kind, room.id);
    };
    socket.on("connect", rejoin);

    const listeners = KINDS.map((kind) => {
      const onMessage = (payload: unknown) => {
        if (!payload || typeof payload !== "object") return;
        const raw = payload as Record<string, unknown>;
        const room = activeRef.current;
        const roomId =
          roomIdOf(kind, raw) ?? (room?.kind === kind ? room.id : undefined);
        dispatch(refreshChatList(kind));
        if (!roomId || (myIdRef.current && raw.senderId === myIdRef.current)) {
          return;
        }
        if (room?.kind === kind && room.id === roomId) {
          dispatch(addChatMessage(room, toChatMessage(raw)));
          // Admins don't mark threads read (same as the Flutter admin app).
          if (!room.admin) void markRead(room);
        }
      };
      socket.on(NEW_MESSAGE_EVENT[kind], onMessage);
      return () => socket.off(NEW_MESSAGE_EVENT[kind], onMessage);
    });

    return () => {
      socket.off("connect", rejoin);
      listeners.forEach((off) => off());
      socketRef.current = null;
      releaseChatSocket(socket);
    };
  }, [token, dispatch, markRead]);

  // Join the open room; leave it when another one opens.
  const activeKind = active?.kind;
  const activeId = active?.id;
  useEffect(() => {
    const socket = socketRef.current;
    if (!socket || !activeKind || !activeId) return;
    if (socket.connected) joinChatRoom(socket, activeKind, activeId);
    return () => leaveChatRoom(socket, activeKind, activeId);
  }, [activeKind, activeId]);
}
