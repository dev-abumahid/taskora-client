import { ChatContactsPanel } from "@/components/chat/chat-contacts-panel";
import { ChatConversation } from "@/components/chat/chat-conversation";
import { ChatEmptyState } from "@/components/chat/chat-empty-state";
import { kindFromSegment } from "@/components/chat/chat-kinds";
import { useChatSocket } from "@/components/chat/use-chat-socket";
import { QueryState } from "@/components/shared/query-state";
import { RequireAuth } from "@/components/shared/require-auth";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetProfileCompletenessQuery } from "@/redux/apis/provider.api";
import type { T_chat_ref } from "@/types/chat";
import { cn } from "cn";
import { useParams, useSearchParams } from "react-router";

/** The open conversation from the URL: chat/:id or chat/:segment/:id. */
function useChatRoom(): T_chat_ref | null {
  const { segment, conversationId } = useParams();
  const kind = kindFromSegment(segment);
  return kind && conversationId ? { kind, id: conversationId } : null;
}

function ProviderChat() {
  const room = useChatRoom();
  const [params, setParams] = useSearchParams();
  const search = params.get("q") ?? "";
  useChatSocket(room);

  const setSearch = (next: string) =>
    setParams(
      (current) => {
        const result = new URLSearchParams(current);
        if (next) result.set("q", next);
        else result.delete("q");
        return result;
      },
      { replace: true },
    );

  return (
    <div className="flex h-[calc(100svh-5rem)] min-h-112 gap-5 pt-4">
      {/* Phones show the list or the open conversation; lg shows both. */}
      <div
        className={cn(
          "min-h-0 w-full flex-col lg:flex lg:w-80 lg:shrink-0 xl:w-96",
          room ? "hidden" : "flex",
        )}
      >
        <ChatContactsPanel
          search={search}
          onSearch={setSearch}
          selectedId={room?.id}
        />
      </div>
      <div
        className={cn(
          "min-h-0 flex-1 flex-col lg:flex",
          room ? "flex" : "hidden",
        )}
      >
        {room ? (
          <ChatConversation key={`${room.kind}-${room.id}`} room={room} />
        ) : (
          <ChatEmptyState />
        )}
      </div>
    </div>
  );
}

/** Chat needs a completed provider profile, as in the Flutter app. */
function ProfileGate() {
  const { data, isLoading, isError, refetch } =
    useGetProfileCompletenessQuery();
  const isComplete = data?.data?.profile === "completed";

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={!isComplete}
      onRetry={refetch}
      loading={<Skeleton className="mt-4 h-[calc(100svh-6rem)] rounded-xl" />}
      errorMessage="Failed to load your profile."
      emptyMessage="Please complete your profile to access messages."
      className="min-h-[60svh] text-base font-semibold text-foreground"
    >
      <ProviderChat />
    </QueryState>
  );
}

/** Direct messages, warning threads and support tickets, live over Socket.IO. */
export default function ProviderChatPage() {
  return (
    <RequireAuth>
      <ProfileGate />
    </RequireAuth>
  );
}
