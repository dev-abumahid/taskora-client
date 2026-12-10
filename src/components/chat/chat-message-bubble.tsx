import type { T_chat_message } from "@/types/chat";
import { cn } from "cn";
import { Check, CheckCheck } from "lucide-react";
import { ChatAttachment } from "./chat-attachment";
import { formatChatStamp } from "./chat-format";
import { ChatJobPreview } from "./chat-job-preview";

type ChatMessageBubbleProps = {
  message: T_chat_message;
  isMine: boolean;
  /** Read ticks; only direct messages have read receipts. */
  showStatus: boolean;
};

export function ChatMessageBubble({
  message,
  isMine,
  showStatus,
}: ChatMessageBubbleProps) {
  return (
    <div
      className={cn(
        "flex max-w-[85%] flex-col gap-1 sm:max-w-[70%] lg:max-w-[60%]",
        isMine ? "items-end self-end" : "items-start self-start",
      )}
    >
      {(message.body || message.jobPreview) && (
        <div
          className={cn(
            "rounded-2xl px-3.5 py-2 text-sm break-words whitespace-pre-wrap",
            isMine
              ? "rounded-br-sm bg-primary text-primary-foreground"
              : "rounded-bl-sm border bg-muted text-foreground",
          )}
        >
          {message.jobPreview && (
            <ChatJobPreview job={message.jobPreview} isMine={isMine} />
          )}
          {message.body}
        </div>
      )}
      {message.attachments.length > 0 && (
        <div className={cn("flex flex-wrap gap-2", isMine && "justify-end")}>
          {message.attachments.map((attachment, index) => (
            <ChatAttachment
              key={attachment.url + index}
              attachment={attachment}
              isMine={isMine}
            />
          ))}
        </div>
      )}
      <div className="flex items-center gap-1 text-[0.7rem] text-muted-foreground">
        <time dateTime={message.createdAt}>
          {formatChatStamp(message.createdAt)}
        </time>
        {isMine &&
          showStatus &&
          (message.isRead ? (
            <CheckCheck className="size-3.5 text-primary" aria-label="Seen" />
          ) : (
            <Check className="size-3.5" aria-label="Sent" />
          ))}
      </div>
    </div>
  );
}
