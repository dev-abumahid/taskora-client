import { MessagesSquare } from "lucide-react";

export function ChatEmptyState() {
  return (
    <section className="flex flex-1 flex-col items-center justify-center gap-3 rounded-xl border bg-card p-6 text-center text-sm text-muted-foreground">
      <MessagesSquare className="size-10 text-primary" aria-hidden />
      Select a conversation
    </section>
  );
}
