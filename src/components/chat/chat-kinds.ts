import type { T_chat_kind, T_storage_folder } from "@/types/chat";

type ChatKindConfig = {
  kind: T_chat_kind;
  /** URL segment before the id; direct messages have none. */
  segment: string | null;
  title: string;
  emptyMessage: string;
  closedMessage: string;
  uploadFolder: T_storage_folder;
};

export const CHAT_KINDS: ChatKindConfig[] = [
  {
    kind: "direct",
    segment: null,
    title: "Direct Messages",
    emptyMessage: "No conversations yet",
    closedMessage: "The user is not available",
    uploadFolder: "conversations",
  },
  {
    kind: "warning",
    segment: "warning-threads",
    title: "Warning Threads",
    emptyMessage: "No active warnings",
    closedMessage: "This thread has been closed by admin",
    uploadFolder: "warning-threads",
  },
  {
    kind: "support",
    segment: "support-tickets",
    title: "Support Tickets",
    emptyMessage: "No open tickets",
    closedMessage: "This thread has been closed by admin",
    uploadFolder: "support",
  },
];

export const chatKindConfig = (kind: T_chat_kind) =>
  CHAT_KINDS.find((config) => config.kind === kind) ?? CHAT_KINDS[0];

/** The kind a URL segment stands for, or null if it isn't one. */
export function kindFromSegment(segment: string | undefined) {
  if (!segment) return "direct" as const;
  return CHAT_KINDS.find((config) => config.segment === segment)?.kind ?? null;
}

/** Files the composer accepts (same list as the Flutter app). */
export const ACCEPTED_FILES = ".jpg,.jpeg,.png,.webp,.pdf,.doc,.docx,.txt";
export const MAX_ATTACHMENTS = 10;

/** The two lists an admin sees, Support Tickets first (as in Flutter). */
export const ADMIN_CHAT_KINDS: T_chat_kind[] = ["support", "warning"];

/** A conversation under a messages page: base/:id or base/:segment/:id. */
export function chatRoomPath(base: string, kind: T_chat_kind, id: string) {
  const { segment } = chatKindConfig(kind);
  return `${base}/${segment ? `${segment}/` : ""}${encodeURIComponent(id)}`;
}
