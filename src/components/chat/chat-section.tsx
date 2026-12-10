import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import {
  useGetChatListInfiniteQuery,
  useGetChatUnreadCountQuery,
} from "@/redux/apis/chat.api";
import type { T_chat_contact, T_chat_kind } from "@/types/chat";
import { cn } from "cn";
import { ChevronDown, LoaderCircle, RotateCw } from "lucide-react";
import { useId, useState } from "react";
import { ChatContactTile } from "./chat-contact-tile";
import { chatKindConfig } from "./chat-kinds";
import { UnreadBadge } from "./unread-badge";

type ChatSectionProps = {
  kind: T_chat_kind;
  search: string;
  selectedId?: string;
  /** The page a contact opens. */
  hrefFor: (contact: T_chat_contact) => string;
  /** List every user's threads (admin) instead of your own. */
  admin?: boolean;
};

/** One collapsible list: Direct Messages, Warning Threads or Support Tickets. */
export function ChatSection({
  kind,
  search,
  selectedId,
  hrefFor,
  admin,
}: ChatSectionProps) {
  const { title, emptyMessage } = chatKindConfig(kind);
  const [isOpen, setIsOpen] = useState(true);
  const listId = useId();
  const { data: unread = 0 } = useGetChatUnreadCountQuery(kind);
  const {
    data,
    isLoading,
    isError,
    isFetching,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetChatListInfiniteQuery({
    kind,
    search: search || undefined,
    admin,
  });
  const contacts = data?.pages.flatMap((page) => page.items) ?? [];
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  return (
    <section className="flex shrink-0 flex-col rounded-xl border bg-card">
      <header className="flex items-center gap-2 px-3 py-2">
        <h3 className="text-sm font-semibold text-foreground">{title}</h3>
        <UnreadBadge count={unread} />
        <Button
          variant="ghost"
          size="icon-sm"
          className="ml-auto"
          onClick={() => void refetch()}
          disabled={isFetching}
          aria-label={`Refresh ${title}`}
        >
          <RotateCw className={cn(isFetching && "animate-spin")} />
        </Button>
        <Button
          variant="ghost"
          size="icon-sm"
          onClick={() => setIsOpen((open) => !open)}
          aria-expanded={isOpen}
          aria-controls={listId}
          aria-label={isOpen ? `Collapse ${title}` : `Expand ${title}`}
        >
          <ChevronDown
            className={cn("transition-transform", isOpen && "rotate-180")}
          />
        </Button>
      </header>

      {isOpen && (
        <div
          id={listId}
          className="max-h-72 min-h-16 overflow-y-auto border-t lg:max-h-[38svh]"
        >
          {isLoading ? (
            <div className="flex flex-col gap-2 p-3" aria-busy="true">
              {Array.from({ length: 3 }, (_, index) => (
                <Skeleton key={index} className="h-12 rounded-lg" />
              ))}
            </div>
          ) : isError ? (
            <div
              role="alert"
              className="flex flex-col items-center gap-2 p-4 text-center text-xs text-muted-foreground"
            >
              Failed to load {title.toLowerCase()}.
              <Button
                variant="outline"
                size="sm"
                onClick={() => void refetch()}
              >
                Retry
              </Button>
            </div>
          ) : contacts.length === 0 ? (
            <p className="p-4 text-center text-xs text-muted-foreground">
              {emptyMessage}
            </p>
          ) : (
            <ul>
              {contacts.map((contact) => (
                <li key={contact.id}>
                  <ChatContactTile
                    contact={contact}
                    isSelected={contact.id === selectedId}
                    to={hrefFor(contact)}
                  />
                </li>
              ))}
            </ul>
          )}
          <div ref={sentinel} aria-hidden />
          {isFetchingNextPage && (
            <div className="flex justify-center py-2" role="status">
              <LoaderCircle
                className="size-4 animate-spin text-primary"
                aria-hidden
              />
              <span className="sr-only">Loading more</span>
            </div>
          )}
        </div>
      )}
    </section>
  );
}
