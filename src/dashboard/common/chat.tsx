import { ChatContactsPanel } from "@/components/chat/chat-contacts-panel";
import { ChatConversation } from "@/components/chat/chat-conversation";
import { ChatEmptyState } from "@/components/chat/chat-empty-state";
import { chatRoomPath, kindFromSegment } from "@/components/chat/chat-kinds";
import { ChatLayout } from "@/components/chat/chat-layout";
import { useChatSearch } from "@/components/chat/use-chat-search";
import { useChatSocket } from "@/components/chat/use-chat-socket";
import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetProfileCompletenessQuery } from "@/redux/apis/provider.api";
import type { T_chat_ref } from "@/types/chat";
import { useParams } from "react-router";

/** The open conversation from the URL: chat/:id or chat/:segment/:id. */
function useChatRoom(): T_chat_ref | null {
  const { segment, conversationId } = useParams();
  const kind = kindFromSegment(segment);
  return kind && conversationId ? { kind, id: conversationId } : null;
}

const MESSAGES_BASE = "/dashboard/message";

function Chat() {
  const room = useChatRoom();
  const [search, setSearch] = useChatSearch();
  useChatSocket(room);

  return (
    <ChatLayout
      hasRoom={room !== null}
      contacts={
        <ChatContactsPanel
          search={search}
          onSearch={setSearch}
          selectedId={room?.id}
          hrefFor={(contact) =>
            chatRoomPath(MESSAGES_BASE, contact.kind, contact.id)
          }
        />
      }
      conversation={
        room ? (
          <ChatConversation
            key={`${room.kind}-${room.id}`}
            room={room}
            backTo={MESSAGES_BASE}
          />
        ) : (
          <ChatEmptyState />
        )
      }
    />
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
      <Chat />
    </QueryState>
  );
}

/** Direct messages, warning threads and support tickets, live over Socket.IO. */
export default function ChatPage() {
  return <ProfileGate />;
}
