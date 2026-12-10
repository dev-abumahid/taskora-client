import { cn } from "cn";
import type { ReactNode } from "react";

type ChatLayoutProps = {
  /** Whether a conversation is open (phones then show it instead of the list). */
  hasRoom: boolean;
  contacts: ReactNode;
  conversation: ReactNode;
};

/** Contacts beside the conversation; phones show one or the other. */
export function ChatLayout({
  hasRoom,
  contacts,
  conversation,
}: ChatLayoutProps) {
  return (
    <div className="flex h-[calc(100svh-5rem)] min-h-112 gap-5 pt-4">
      <div
        className={cn(
          "min-h-0 w-full flex-col lg:flex lg:w-80 lg:shrink-0 xl:w-96",
          hasRoom ? "hidden" : "flex",
        )}
      >
        {contacts}
      </div>
      <div
        className={cn(
          "min-h-0 flex-1 flex-col lg:flex",
          hasRoom ? "flex" : "hidden",
        )}
      >
        {conversation}
      </div>
    </div>
  );
}
