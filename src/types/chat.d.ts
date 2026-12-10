/** Direct messages, admin warning threads, or support tickets. */
export type T_chat_kind = "direct" | "warning" | "support";

export type T_chat_ref = {
  kind: T_chat_kind;
  id: string;
  /** Opened by an admin: messages go through the /admin/… endpoints. */
  admin?: boolean;
};

/** One row in the contacts list, whatever its kind. */
export type T_chat_contact = {
  id: string;
  kind: T_chat_kind;
  title: string;
  subtitle: string;
  avatarUrl?: string;
  unreadCount: number;
  time?: string;
};

export type T_chat_contacts_page = {
  items: T_chat_contact[];
  page: number;
  totalPages: number;
};

/** The other side of a conversation, shown in its header. */
export type T_chat_peer = {
  name: string;
  email?: string;
  avatarUrl?: string;
  /** Deleted user (direct) or a thread closed by admin. */
  isClosed: boolean;
};

export type T_chat_attachment = {
  url: string;
  name: string;
  mimeType: string;
};

export type T_chat_job_preview = {
  id: string;
  title: string;
  budgetPrice: number;
  locationText?: string;
  categoryName?: string;
};

export type T_chat_message = {
  id: string;
  body: string;
  createdAt: string;
  senderId?: string;
  /** "admin" or the user's role; set on warning / support messages. */
  senderType?: string;
  senderName?: string;
  isRead?: boolean;
  jobPreview?: T_chat_job_preview;
  attachments: T_chat_attachment[];
};

export type T_chat_messages_page = {
  items: T_chat_message[];
  page: number;
  totalPages: number;
};

export type T_chat_send = T_chat_ref & {
  body: string;
  attachments: T_chat_attachment[];
};

/** Azure Blob folder for uploaded files (StorageFolder in Flutter). */
export type T_storage_folder =
  | "conversations"
  | "warning-threads"
  | "support"
  | "profile"
  | "verification"
  | "jobs"
  | "refund-requests"
  | "categories";
