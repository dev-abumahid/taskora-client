import { AdminChatActions } from "@/components/admin-chat/admin-chat-actions";
import { ChatContactsPanel } from "@/components/chat/chat-contacts-panel";
import { ChatConversation } from "@/components/chat/chat-conversation";
import { ChatEmptyState } from "@/components/chat/chat-empty-state";
import {
  ADMIN_CHAT_KINDS,
  chatRoomPath,
  kindFromSegment,
} from "@/components/chat/chat-kinds";
import { ChatLayout } from "@/components/chat/chat-layout";
import { useChatSearch } from "@/components/chat/use-chat-search";
import { useChatSocket } from "@/components/chat/use-chat-socket";
import { PATHS } from "@/routes/paths";
import type { T_chat_ref } from "@/types/chat";
import { useParams } from "react-router";

/** The open thread from the URL: messages/:segment/:id (support or warning). */
function useAdminChatRoom(): T_chat_ref | null {
  const { segment, conversationId } = useParams();
  const kind = segment ? kindFromSegment(segment) : null;
  if (!kind || kind === "direct" || !conversationId) return null;
  return { kind, id: conversationId, admin: true };
}

/** Admin inbox: every support ticket and warning thread, live over Socket.IO. */
export default function AdminMessagePage() {
  const room = useAdminChatRoom();
  const [search, setSearch] = useChatSearch();
  useChatSocket(room);

  return (
    <ChatLayout
      hasRoom={room !== null}
      contacts={
        <ChatContactsPanel
          admin
          kinds={ADMIN_CHAT_KINDS}
          search={search}
          onSearch={setSearch}
          selectedId={room?.id}
          hrefFor={(contact) =>
            chatRoomPath(PATHS.adminMessages, contact.kind, contact.id)
          }
        />
      }
      conversation={
        room ? (
          <ChatConversation
            key={`${room.kind}-${room.id}`}
            room={room}
            backTo={PATHS.adminMessages}
            headerActions={<AdminChatActions room={room} />}
          />
        ) : (
          <ChatEmptyState />
        )
      }
    />
  );
}
