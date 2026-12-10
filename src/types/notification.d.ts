/** One notification (NotificationItem in Flutter). */
export type T_notification = {
  id: string;
  title: string;
  body: string;
  /** e.g. "chat", "message", "payment", "task". */
  type: string;
  /** Extra data; `conversationId` links a message notification to its chat. */
  data?: Record<string, unknown> | null;
  readAt?: string | null;
  sentAt?: string | null;
  createdAt?: string | null;
};

/** GET /notifications response data. */
export type T_notifications_page = {
  items: T_notification[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};
