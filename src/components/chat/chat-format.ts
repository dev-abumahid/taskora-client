const clock = new Intl.DateTimeFormat("en-AU", {
  hour: "numeric",
  minute: "2-digit",
  hour12: true,
});
const dayClock = new Intl.DateTimeFormat("en-AU", {
  weekday: "short",
  hour: "numeric",
  minute: "2-digit",
  hour12: true,
});

/** "3:05 pm", for the contacts list. */
export const formatChatClock = (iso: string) => clock.format(new Date(iso));

/** "Mon 3:05 pm", under a message. */
export const formatChatStamp = (iso: string) => dayClock.format(new Date(iso));

/** First letters of a name, for an avatar placeholder. */
export function initials(name: string) {
  return (
    name
      .split(/\s+/)
      .filter(Boolean)
      .slice(0, 2)
      .map((part) => part[0]?.toUpperCase())
      .join("") || "?"
  );
}

/** "Just now", "5m ago", "3h ago", "2d ago" (the header dropdown). */
export function formatShortAgo(iso: string) {
  const minutes = Math.floor((Date.now() - new Date(iso).getTime()) / 60000);
  if (minutes < 1) return "Just now";
  if (minutes < 60) return `${minutes}m ago`;
  const hours = Math.floor(minutes / 60);
  if (hours < 24) return `${hours}h ago`;
  return `${Math.floor(hours / 24)}d ago`;
}
