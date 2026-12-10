import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { PATHS } from "@/routes/paths";
import type { T_chat_peer } from "@/types/chat";
import { ArrowLeft } from "lucide-react";
import type { ReactNode } from "react";
import { Link } from "react-router";
import { ChatAvatar } from "./chat-avatar";

type ChatPeerHeaderProps = {
  peer?: T_chat_peer;
  isLoading: boolean;
  /** Shown at the right; wraps below the name on narrow screens. */
  actions?: ReactNode;
  /** Where the phone back button goes. */
  backTo?: string;
};

/** Who you're talking to; on phones also the way back to the list. */
export function ChatPeerHeader({
  peer,
  isLoading,
  actions,
  backTo = PATHS.providerChat,
}: ChatPeerHeaderProps) {
  return (
    <header className="flex flex-wrap items-center gap-3 border-b p-3">
      <Button asChild variant="ghost" size="icon" className="lg:hidden">
        <Link to={backTo} aria-label="Back to conversations">
          <ArrowLeft />
        </Link>
      </Button>
      {isLoading ? (
        <>
          <Skeleton className="size-10 rounded-full" />
          <div className="flex flex-col gap-1.5">
            <Skeleton className="h-4 w-32" />
            <Skeleton className="h-3 w-44" />
          </div>
        </>
      ) : (
        <>
          <ChatAvatar name={peer?.name ?? "User"} url={peer?.avatarUrl} />
          <div className="min-w-0 flex-1">
            <h2 className="truncate text-base font-semibold text-foreground">
              {peer?.name ?? "User"}
            </h2>
            {peer?.email && (
              <p className="truncate text-xs text-muted-foreground">
                {peer.email}
              </p>
            )}
          </div>
        </>
      )}
      {actions && (
        <div className="ml-auto flex shrink-0 flex-wrap items-center gap-2">
          {actions}
        </div>
      )}
    </header>
  );
}
