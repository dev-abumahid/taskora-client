import { Skeleton } from "@/components/ui/skeleton";
import { Button } from "@/components/ui/button";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useGetChatMessagesInfiniteQuery } from "@/redux/apis/chat.api";
import { useAppSelector } from "@/redux/hooks";
import type { T_chat_message, T_chat_ref } from "@/types/chat";
import { LoaderCircle } from "lucide-react";
import { ChatMessageBubble } from "./chat-message-bubble";

type ChatMessageListProps = {
  room: T_chat_ref;
};

/**
 * Newest message at the bottom; scrolling up loads older ones. The list is
 * `flex-col-reverse`, so it starts scrolled to the bottom.
 */
export function ChatMessageList({ room }: ChatMessageListProps) {
  const myId = useAppSelector((state) => state.auth.id);
  const {
    data,
    isLoading,
    isError,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetChatMessagesInfiniteQuery(room, {
    refetchOnMountOrArgChange: true,
  });
  const messages = data?.pages.flatMap((page) => page.items) ?? [];
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  // Admin threads mark who wrote by type; direct messages by sender id.
  const isMine = (message: T_chat_message) => {
    if (room.kind === "direct") return message.senderId === myId;
    const fromAdmin = message.senderType === "admin";
    return room.admin ? fromAdmin : !fromAdmin;
  };

  if (isLoading) {
    return (
      <div
        className="flex flex-1 flex-col justify-end gap-3 p-4"
        aria-busy="true"
      >
        <Skeleton className="h-10 w-1/2 rounded-2xl" />
        <Skeleton className="h-10 w-2/5 self-end rounded-2xl" />
        <Skeleton className="h-16 w-3/5 rounded-2xl" />
      </div>
    );
  }
  if (isError) {
    return (
      <div
        role="alert"
        className="flex flex-1 flex-col items-center justify-center gap-3 text-sm text-muted-foreground"
      >
        Failed to load messages.
        <Button variant="outline" size="sm" onClick={() => void refetch()}>
          Retry
        </Button>
      </div>
    );
  }
  if (messages.length === 0) {
    return (
      <p className="flex flex-1 items-center justify-center text-sm text-muted-foreground">
        No Messages
      </p>
    );
  }

  return (
    <ol
      className="flex min-h-0 flex-1 flex-col-reverse gap-3 overflow-y-auto p-4"
      aria-label="Messages"
    >
      {messages.map((message) => (
        <li key={message.id} className="flex flex-col">
          <ChatMessageBubble
            message={message}
            isMine={isMine(message)}
            showStatus={room.kind === "direct"}
          />
        </li>
      ))}
      <li aria-hidden>
        <div ref={sentinel} />
        {isFetchingNextPage && (
          <div className="flex justify-center py-2">
            <LoaderCircle className="size-5 animate-spin text-primary" />
          </div>
        )}
      </li>
    </ol>
  );
}
