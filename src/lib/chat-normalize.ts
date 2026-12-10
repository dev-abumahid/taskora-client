import type {
  T_chat_attachment,
  T_chat_contact,
  T_chat_kind,
  T_chat_message,
  T_chat_peer,
} from "@/types/chat";

type Json = Record<string, unknown>;

const asObject = (value: unknown): Json =>
  value && typeof value === "object" ? (value as Json) : {};
const asString = (value: unknown) =>
  typeof value === "string" ? value : undefined;
const asNumber = (value: unknown) =>
  typeof value === "number" ? value : Number(value) || 0;

const MIME_BY_EXTENSION: Record<string, string> = {
  jpg: "image/jpeg",
  jpeg: "image/jpeg",
  png: "image/png",
  webp: "image/webp",
  pdf: "application/pdf",
  doc: "application/msword",
  docx: "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
  txt: "text/plain",
};

export function fileNameFromUrl(url: string) {
  const path = url.split("?")[0];
  return decodeURIComponent(path.slice(path.lastIndexOf("/") + 1)) || "file";
}

export function mimeFromName(name: string) {
  const extension = name.split(".").pop()?.toLowerCase() ?? "";
  return MIME_BY_EXTENSION[extension] ?? "application/octet-stream";
}

/** Direct messages carry {url,name,mimeType}; admin threads plain URLs. */
function toAttachment(value: unknown): T_chat_attachment | null {
  if (typeof value === "string") {
    const name = fileNameFromUrl(value);
    return { url: value, name, mimeType: mimeFromName(name) };
  }
  const json = asObject(value);
  const url = asString(json.url);
  if (!url) return null;
  const name = asString(json.name) || fileNameFromUrl(url);
  return { url, name, mimeType: asString(json.mimeType) || mimeFromName(name) };
}

export function toChatMessage(value: unknown): T_chat_message {
  const json = asObject(value);
  const job = json.jobPreview ? asObject(json.jobPreview) : null;
  const attachments = Array.isArray(json.attachments) ? json.attachments : [];
  return {
    id: asString(json.id) ?? "",
    body: asString(json.body) ?? "",
    createdAt: asString(json.createdAt) ?? new Date().toISOString(),
    senderId: asString(json.senderId),
    senderType: asString(json.senderType),
    senderName: asString(json.senderName),
    isRead: typeof json.isRead === "boolean" ? json.isRead : undefined,
    jobPreview: job
      ? {
          id: asString(job.id) ?? "",
          title: asString(job.title) ?? "",
          budgetPrice: asNumber(job.budgetPrice),
          locationText: asString(job.locationText),
          categoryName: asString(asObject(job.category).name),
        }
      : undefined,
    attachments: attachments
      .map(toAttachment)
      .filter((item): item is T_chat_attachment => item !== null),
  };
}

/** A row of the admin lists (GET /admin/support-tickets, /admin/warning-threads). */
function toAdminChatContact(kind: T_chat_kind, json: Json): T_chat_contact {
  const unreadCount = asNumber(json.unreadCount);
  if (kind === "warning") {
    return {
      id: asString(json.threadId) ?? asString(json.id) ?? "",
      kind,
      title: asString(json.recipientName) || "User",
      subtitle: asString(json.lastUserMessageSnippet) ?? "",
      avatarUrl: asString(json.recipientAvatarUrl),
      unreadCount,
      time: asString(json.lastUserMessageAt),
    };
  }
  return {
    id: asString(json.id) ?? "",
    kind,
    title: asString(json.senderName) || "User",
    subtitle: asString(json.lastMessageBody) ?? "",
    avatarUrl: asString(json.senderAvatarUrl),
    unreadCount,
    time: asString(json.lastMessageAt) ?? asString(json.createdAt),
  };
}

export function toChatContact(
  kind: T_chat_kind,
  value: unknown,
  admin = false,
): T_chat_contact {
  const json = asObject(value);
  if (admin) return toAdminChatContact(kind, json);
  const id = asString(json.id) ?? "";
  const unreadCount = asNumber(json.unreadCount);

  if (kind === "direct") {
    const other = asObject(json.otherParticipant);
    const last = asObject(json.lastMessage);
    return {
      id,
      kind,
      title: asString(other.name) || "User",
      subtitle: asString(last.body) ?? "",
      avatarUrl: asString(other.avatarUrl),
      unreadCount,
      time: asString(last.createdAt),
    };
  }
  if (kind === "warning") {
    const ref = asString(json.reportRef);
    const body = asString(json.lastMessageBody) ?? "";
    return {
      id,
      kind,
      title: "Admin",
      subtitle: ref ? `${ref}: ${body}` : body,
      unreadCount,
      time: asString(json.lastMessageAt) ?? asString(json.createdAt),
    };
  }
  return {
    id,
    kind,
    title: asString(json.subject) || "Support ticket",
    subtitle: asString(json.lastMessageBody) ?? "",
    unreadCount,
    time: asString(json.lastMessageAt) ?? asString(json.createdAt),
  };
}

export function toChatPeer(kind: T_chat_kind, value: unknown): T_chat_peer {
  const json = asObject(value);
  return {
    name: asString(json.name) || "User",
    email: asString(json.email),
    avatarUrl: asString(json.avatarUrl),
    isClosed: Boolean(kind === "direct" ? json.isDeleted : json.isClosed),
  };
}

/** The page data of a paged list response, with safe defaults. */
export function toPage(value: unknown) {
  const data = asObject(asObject(value).data);
  return {
    items: Array.isArray(data.items) ? (data.items as unknown[]) : [],
    page: asNumber(data.page) || 1,
    totalPages: asNumber(data.totalPages) || 1,
  };
}
