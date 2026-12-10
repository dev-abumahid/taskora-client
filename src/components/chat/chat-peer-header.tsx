import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { PATHS } from "@/routes/paths";
import type { T_chat_peer } from "@/types/chat";
import { ArrowLeft } from "lucide-react";
import { Link } from "react-router";
import { ChatAvatar } from "./chat-avatar";

type ChatPeerHeaderProps = {
  peer?: T_chat_peer;
  isLoading: boolean;
};

/** Who you're talking to; on phones also the way back to the list. */
export function ChatPeerHeader({ peer, isLoading }: ChatPeerHeaderProps) {
  return (
    <header className="flex items-center gap-3 border-b p-3">
      <Button asChild variant="ghost" size="icon" className="lg:hidden">
        <Link to={PATHS.providerChat} aria-label="Back to conversations">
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
          <div className="min-w-0">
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
    </header>
  );
}
