import {
  useGetChatPeerQuery,
  useMarkChatReadMutation,
} from "@/redux/apis/chat.api";
import type { T_chat_ref } from "@/types/chat";
import { useEffect } from "react";
import { ChatComposer } from "./chat-composer";
import { chatKindConfig } from "./chat-kinds";
import { ChatMessageList } from "./chat-message-list";
import { ChatPeerHeader } from "./chat-peer-header";

type ChatConversationProps = {
  room: T_chat_ref;
};

/** Header, messages and composer of one conversation. */
export function ChatConversation({ room }: ChatConversationProps) {
  const { data: peer, isLoading } = useGetChatPeerQuery(room);
  const [markRead] = useMarkChatReadMutation();
  const { kind, id } = room;

  // Opening a conversation reads it.
  useEffect(() => {
    void markRead({ kind, id });
  }, [markRead, kind, id]);

  return (
    <section className="flex min-h-0 flex-1 flex-col overflow-hidden rounded-xl border bg-card">
      <ChatPeerHeader peer={peer} isLoading={isLoading} />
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
