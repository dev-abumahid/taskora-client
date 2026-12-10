import {
  useGetChatPeerQuery,
  useMarkChatReadMutation,
} from "@/redux/apis/chat.api";
import type { T_chat_ref } from "@/types/chat";
import { useEffect, type ReactNode } from "react";
import { ChatComposer } from "./chat-composer";
import { chatKindConfig } from "./chat-kinds";
import { ChatMessageList } from "./chat-message-list";
import { ChatPeerHeader } from "./chat-peer-header";

type ChatConversationProps = {
  room: T_chat_ref;
  /** Buttons at the right of the header, e.g. the admin's Close / Export. */
  headerActions?: ReactNode;
  /** Where the phone back button goes. */
  backTo?: string;
};

/** Header, messages and composer of one conversation. */
export function ChatConversation({
  room,
  headerActions,
  backTo,
}: ChatConversationProps) {
  const { data: peer, isLoading } = useGetChatPeerQuery(room);
  const [markRead] = useMarkChatReadMutation();
  const { kind, id, admin } = room;

  // Opening a conversation reads it (users only; admins never mark read).
  useEffect(() => {
    if (!admin) void markRead({ kind, id });
  }, [markRead, kind, id, admin]);

  return (
    <section className="flex min-h-0 flex-1 flex-col overflow-hidden rounded-xl border bg-card">
      <ChatPeerHeader
        peer={peer}
        isLoading={isLoading}
        actions={headerActions}
        backTo={backTo}
      />
      <ChatMessageList room={room} />
      {peer?.isClosed ? (
        <p className="border-t p-4 text-center text-sm text-muted-foreground">
          {chatKindConfig(kind).closedMessage}
        </p>
      ) : (
        <ChatComposer key={`${kind}-${id}`} room={room} />
      )}
    </section>
  );
}
