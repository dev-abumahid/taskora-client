import type { T_chat_contact } from "@/types/chat";
import { cn } from "cn";
import { Link } from "react-router";
import { ChatAvatar } from "./chat-avatar";
import { formatShortAgo } from "./chat-format";

type ChatDropdownTileProps = {
  contact: T_chat_contact;
  onOpen: () => void;
};

/** One conversation in the header dropdown; unread ones are highlighted. */
export function ChatDropdownTile({ contact, onOpen }: ChatDropdownTileProps) {
  const hasUnread = contact.unreadCount > 0;
  return (
    <Link
      to={`/dashboard/message/${contact?.id}`}
      onClick={onOpen}
      className={cn(
        "flex items-start gap-3 px-4 py-3 transition-colors hover:bg-muted/60 focus-visible:bg-muted/60 focus-visible:outline-none",
        hasUnread && "bg-accent/60",
      )}
    >
      <ChatAvatar name={contact.title} url={contact.avatarUrl} />
      <div className="flex min-w-0 flex-1 flex-col gap-0.5">
        <div className="flex items-center gap-2">
          <span className="min-w-0 flex-1 truncate text-sm font-semibold text-foreground">
            {contact.title}
          </span>
          {contact.time && (
            <time
              dateTime={contact.time}
              className="shrink-0 text-[0.7rem] text-muted-foreground"
            >
              {formatShortAgo(contact.time)}
            </time>
          )}
        </div>
        {contact.subtitle && (
          <p
            className={cn(
              "truncate text-xs",
              hasUnread
                ? "font-medium text-foreground"
                : "text-muted-foreground",
            )}
          >
            {contact.subtitle}
          </p>
        )}
      </div>
      {hasUnread && (
        <span className="mt-1.5 size-2 shrink-0 rounded-full bg-primary">
          <span className="sr-only">Unread</span>
        </span>
      )}
    </Link>
  );
}
