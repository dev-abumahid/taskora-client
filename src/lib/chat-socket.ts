import type { T_chat_kind } from "@/types/chat";
import { io, type Socket } from "socket.io-client";

const SOCKET_URL = import.meta.env.VITE_SOCKET_IO_URL as string | undefined;

/** Events the server pushes, per chat kind (SocketIoService in Flutter). */
export const NEW_MESSAGE_EVENT: Record<T_chat_kind, string> = {
  direct: "conversation.message.new",
  warning: "warning-message.new",
  support: "support-message.new",
};

/** Room join / leave events, per chat kind. */
const ROOM_EVENT: Record<T_chat_kind, string> = {
  direct: "conversation",
  warning: "warning-thread",
  support: "support-ticket",
};

/** Badge with the user's total unread direct messages: `{ count }`. */
export const MESSAGE_BADGE_EVENT = "message.badge";

/** Badge with the user's total unread notifications: `{ count }`. */
export const NOTIFICATION_BADGE_EVENT = "notification.badge";

let shared: { socket: Socket; token: string; users: number } | null = null;
let idleTimer: ReturnType<typeof setTimeout> | undefined;

/** Grace period before the last release disconnects (remounts, page changes). */
const IDLE_DISCONNECT_MS = 2000;

/**
 * One chat connection shared by everything that needs it (header badge,
 * Messages page). Call `releaseChatSocket` when done; shortly after the
 * last release it disconnects.
 */
export function acquireChatSocket(token: string): Socket | null {
  if (!SOCKET_URL) return null;
  clearTimeout(idleTimer);
  if (shared && shared.token !== token) {
    shared.socket.disconnect();
    shared = null;
  }
  if (!shared) {
    const socket = io(SOCKET_URL, {
      transports: ["websocket"],
      auth: { token },
      reconnection: true,
      reconnectionDelay: 1000,
      reconnectionDelayMax: 5000,
    });
    shared = { socket, token, users: 0 };
  }
  shared.users += 1;
  return shared.socket;
}

export function releaseChatSocket(socket: Socket) {
  if (!shared || shared.socket !== socket) {
    socket.disconnect();
    return;
  }
  shared.users -= 1;
  if (shared.users > 0) return;
  clearTimeout(idleTimer);
  idleTimer = setTimeout(() => {
    if (shared && shared.users <= 0) {
      shared.socket.disconnect();
      shared = null;
    }
  }, IDLE_DISCONNECT_MS);
}

export function joinChatRoom(socket: Socket, kind: T_chat_kind, id: string) {
  socket.emit(`join-${ROOM_EVENT[kind]}`, id);
}

export function leaveChatRoom(socket: Socket, kind: T_chat_kind, id: string) {
  socket.emit(`leave-${ROOM_EVENT[kind]}`, id);
}

/** The room a pushed message belongs to, if it says. */
export function roomIdOf(kind: T_chat_kind, message: Record<string, unknown>) {
  const keys = {
    direct: ["conversationId", "conversationID"],
    warning: ["warningThreadId", "warningThreadID"],
    support: ["ticketId", "ticketID"],
  }[kind];
  for (const key of keys) {
    if (typeof message[key] === "string") return message[key];
  }
  return undefined;
}
