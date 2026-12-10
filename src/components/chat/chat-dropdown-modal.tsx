import { Button } from "@/components/ui/button";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import { Skeleton } from "@/components/ui/skeleton";
import { useLoadMoreOnScroll } from "@/hooks/use-load-more-on-scroll";
import { useGetChatListInfiniteQuery } from "@/redux/apis/chat.api";
import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import { LoaderCircle, Mail } from "lucide-react";
import { useState } from "react";
import { Link } from "react-router";
import { ChatDropdownTile } from "./chat-dropdown-tile";
import { useMessageBadge } from "./use-message-badge";

function ChatDropdownList({ onNavigate }: { onNavigate: () => void }) {
  const role = useAppSelector((state) => state.auth.role);
  const {
    data,
    isLoading,
    isError,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = useGetChatListInfiniteQuery(
    { kind: "direct" },
    // Fresh list every time the dropdown opens, as in the Flutter app.
    { refetchOnMountOrArgChange: true },
  );
  const contacts = data?.pages.flatMap((page) => page.items) ?? [];
  const sentinel = useLoadMoreOnScroll({
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  });

  if (isLoading) {
    return (
      <div className="flex flex-col gap-3 p-4" aria-busy="true">
        {Array.from({ length: 3 }, (_, index) => (
          <Skeleton key={index} className="h-12 rounded-lg" />
        ))}
      </div>
    );
  }
  if (isError || contacts.length === 0) {
    return (
      <p
        role={isError ? "alert" : "status"}
        className="p-8 text-center text-sm text-muted-foreground"
      >
        {isError ? "Failed to load messages" : "No messages yet"}
      </p>
    );
  }
  return (
    <div className="min-h-0 flex-1 overflow-y-auto">
      <ul className="divide-y">
        {contacts.map((contact) => (
          <li key={contact.id}>
            <ChatDropdownTile
              contact={contact}
              to={PATHS.roleMessages(role, contact.id)}
              onOpen={onNavigate}
            />
          </li>
        ))}
      </ul>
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
  );
}

type ChatDropdownModalProps = {
  /** Classes for the header icon button. */
  triggerClassName?: string;
};

/**
 * The header's messages icon with its unread badge; opens the latest
 * direct conversations, each linking to the Messages page.
 */
export function ChatDropdownModal({
  triggerClassName,
}: ChatDropdownModalProps) {
  const [open, setOpen] = useState(false);
  const role = useAppSelector((state) => state.auth.role);
  const unread = useMessageBadge();
  const close = () => setOpen(false);

  return (
    <Popover open={open} onOpenChange={setOpen}>
      <PopoverTrigger asChild>
        <button
          type="button"
          aria-label={unread > 0 ? `Messages, ${unread} unread` : "Messages"}
          title="Messages"
          className={triggerClassName}
        >
          <span className="relative">
            <Mail className="size-5" />
            {unread > 0 && (
              <span className="absolute -top-2 -right-2.5 flex h-4 min-w-4 items-center justify-center rounded-full bg-destructive px-1 text-[0.625rem] leading-none font-semibold text-primary-foreground tabular-nums">
                {unread > 99 ? "99+" : unread}
              </span>
            )}
          </span>
        </button>
      </PopoverTrigger>
      <PopoverContent
        align="end"
        sideOffset={8}
        collisionPadding={12}
        className="flex max-h-[min(26.25rem,var(--radix-popover-content-available-height))] w-[min(22.5rem,calc(100vw-1.5rem))] flex-col gap-0 overflow-hidden p-0"
      >
        <h2 className="border-b px-4 py-3 text-base font-semibold text-foreground">
          Messages
        </h2>
        {open && <ChatDropdownList onNavigate={close} />}
        <Button asChild className="h-11 shrink-0 rounded-none font-semibold">
          <Link to={PATHS.roleMessages(role)} onClick={close}>
            View All Messages
          </Link>
        </Button>
      </PopoverContent>
    </Popover>
  );
}
