import { useGetChatUnreadCountQuery } from "@/redux/apis/chat.api";
import { CHAT_KINDS } from "./chat-kinds";
import { ChatSearchForm } from "./chat-search-form";
import { ChatSection } from "./chat-section";
import { UnreadBadge } from "./unread-badge";

type ChatContactsPanelProps = {
  search: string;
  onSearch: (search: string) => void;
  selectedId?: string;
};

/** "Recent Messages": search plus the three collapsible lists. */
export function ChatContactsPanel({
  search,
  onSearch,
  selectedId,
}: ChatContactsPanelProps) {
  const { data: unread = 0 } = useGetChatUnreadCountQuery("direct");

  return (
    <aside className="flex min-h-0 flex-col gap-3" aria-label="Conversations">
      <div className="flex items-center gap-2">
        <h2 className="text-lg font-semibold text-foreground">
          Recent Messages
        </h2>
        <UnreadBadge count={unread} className="ml-auto" />
      </div>
      <ChatSearchForm defaultValue={search} onSearch={onSearch} />
      <div className="-mr-1 flex min-h-0 flex-1 flex-col gap-3 overflow-y-auto pr-1 pb-1">
        {CHAT_KINDS.map(({ kind }) => (
          <ChatSection
            key={kind}
            kind={kind}
            search={search}
            selectedId={selectedId}
          />
        ))}
      </div>
    </aside>
  );
}
