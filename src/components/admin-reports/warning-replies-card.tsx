import { chatRoomPath } from "@/components/chat/chat-kinds";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { Button } from "@/components/ui/button";
import { useGetChatListInfiniteQuery } from "@/redux/apis/chat.api";
import { PATHS } from "@/routes/paths";
import { MessageSquareWarning } from "lucide-react";
import { Link } from "react-router";

const initials = (name: string) =>
  name
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((word) => word[0]?.toUpperCase())
    .join("") || "?";

/**
 * Warned users who replied: each opens its warning thread in Messages.
 * Hidden when there are none (as in Flutter).
 */
export function WarningRepliesCard() {
  const { data } = useGetChatListInfiniteQuery({
    kind: "warning",
    admin: true,
  });
  const threads = data?.pages[0]?.items ?? [];
  if (threads.length === 0) return null;

  return (
    <section
      aria-labelledby="warning-replies"
      className="rounded-xl border bg-card shadow-xs"
    >
      <h2
        id="warning-replies"
        className="flex items-center gap-2 border-b px-4 py-3 text-sm font-semibold text-foreground sm:px-6"
      >
        <MessageSquareWarning className="size-4 text-warning" aria-hidden />
        Warning threads
      </h2>
      <ul className="max-h-72 divide-y overflow-y-auto">
        {threads.map((thread) => (
          <li
            key={thread.id}
            className="flex items-center gap-3 px-4 py-3 sm:px-6"
          >
            <Avatar className="size-10">
              {thread.avatarUrl && (
                <AvatarImage src={thread.avatarUrl} alt="" />
              )}
              <AvatarFallback>{initials(thread.title)}</AvatarFallback>
            </Avatar>
            <div className="min-w-0 flex-1">
              <p className="truncate font-medium text-foreground">
                {thread.title}
              </p>
              <p className="text-xs text-muted-foreground">
                Replied on warning
                {thread.unreadCount > 0 && (
                  <span className="ml-2 rounded-full bg-primary px-1.5 py-0.5 text-[0.65rem] font-semibold text-primary-foreground">
                    {thread.unreadCount} new
                  </span>
                )}
              </p>
            </div>
            <Button asChild size="sm">
              <Link
                to={chatRoomPath(PATHS.adminMessages, "warning", thread.id)}
              >
                Check
              </Link>
            </Button>
          </li>
        ))}
      </ul>
    </section>
  );
}
