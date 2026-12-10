/** "Just now", "5 min ago", "2 hours ago", "3 days ago". */
export function formatNotificationAgo(iso?: string | null) {
  if (!iso) return "";
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return "";
  const minutes = Math.floor((Date.now() - date.getTime()) / 60000);
  if (minutes < 1) return "Just now";
  if (minutes < 60) return `${minutes} min ago`;
  const hours = Math.floor(minutes / 60);
  if (hours < 24) return `${hours} hour${hours > 1 ? "s" : ""} ago`;
  const days = Math.floor(hours / 24);
  return `${days} day${days > 1 ? "s" : ""} ago`;
}

/** The chat a notification points to, if any. */
export function conversationIdOf(data?: Record<string, unknown> | null) {
  const id = data?.conversationId;
  return typeof id === "string" || typeof id === "number" ? String(id) : null;
}
