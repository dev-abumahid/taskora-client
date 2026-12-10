import { useGetChatUnreadCountQuery } from "@/redux/apis/chat.api";
import type { T_chat_contact, T_chat_kind } from "@/types/chat";
import { CHAT_KINDS } from "./chat-kinds";
import { ChatSearchForm } from "./chat-search-form";
import { ChatSection } from "./chat-section";
import { UnreadBadge } from "./unread-badge";

const USER_KINDS = CHAT_KINDS.map((config) => config.kind);

type ChatContactsPanelProps = {
  search: string;
  onSearch: (search: string) => void;
  selectedId?: string;
  /** The page a contact opens. */
  hrefFor: (contact: T_chat_contact) => string;
  /** Lists to show, in order; all three by default. */
  kinds?: T_chat_kind[];
  /** Admin view: every user's threads; the badge totals both lists. */
  admin?: boolean;
};

/** "Recent Messages": search plus the collapsible lists. */
export function ChatContactsPanel({
  search,
  onSearch,
  selectedId,
  hrefFor,
  kinds = USER_KINDS,
  admin = false,
}: ChatContactsPanelProps) {
  const { data: direct = 0 } = useGetChatUnreadCountQuery("direct", {
    skip: admin,
  });
  const { data: support = 0 } = useGetChatUnreadCountQuery("support", {
    skip: !admin,
  });
  const { data: warning = 0 } = useGetChatUnreadCountQuery("warning", {
    skip: !admin,
  });
  const unread = admin ? support + warning : direct;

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
        {kinds.map((kind) => (
          <ChatSection
            key={kind}
            kind={kind}
            search={search}
            selectedId={selectedId}
            hrefFor={hrefFor}
            admin={admin}
          />
        ))}
      </div>
    </aside>
  );
}
