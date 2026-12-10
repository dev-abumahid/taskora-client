import type { T_chat_contact } from "@/types/chat";
import { cn } from "cn";
import { Link } from "react-router";
import { ChatAvatar } from "./chat-avatar";
import { formatChatClock } from "./chat-format";
import { UnreadBadge } from "./unread-badge";

type ChatContactTileProps = {
  contact: T_chat_contact;
  isSelected: boolean;
  /** The conversation's page. */
  to: string;
};

export function ChatContactTile({
  contact,
  isSelected,
  to,
}: ChatContactTileProps) {
  return (
    <Link
      to={to}
      aria-current={isSelected ? "page" : undefined}
      className={cn(
        "flex items-center gap-3 border-b px-3 py-3 transition-colors last:border-b-0 hover:bg-muted/60 focus-visible:bg-muted/60 focus-visible:outline-none",
        isSelected && "bg-accent hover:bg-accent",
      )}
    >
      <ChatAvatar name={contact.title} url={contact.avatarUrl} />
      <div className="flex min-w-0 flex-1 flex-col gap-0.5">
        <div className="flex items-center gap-2">
          <span className="min-w-0 flex-1 truncate text-sm font-semibold text-foreground">
            {contact.title}
          </span>
          <UnreadBadge count={contact.unreadCount} />
        </div>
        <div className="flex items-center gap-2">
          <span className="min-w-0 flex-1 truncate text-xs text-muted-foreground">
            {contact.subtitle}
          </span>
          {contact.time && (
            <time
              dateTime={contact.time}
              className="shrink-0 text-[0.7rem] text-muted-foreground"
            >
              {formatChatClock(contact.time)}
            </time>
          )}
        </div>
      </div>
    </Link>
  );
}
