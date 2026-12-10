import { useGetReadUrlQuery } from "@/redux/apis/storage.api";
import type { T_chat_attachment } from "@/types/chat";
import { cn } from "cn";
import { FileText } from "lucide-react";

type ChatAttachmentProps = {
  attachment: T_chat_attachment;
  isMine: boolean;
};

/** An image thumbnail or a file tile; opens the file in a new tab. */
export function ChatAttachment({ attachment, isMine }: ChatAttachmentProps) {
  // Blobs are private: ask the API for a short-lived read URL.
  const { data: readUrl, isError } = useGetReadUrlQuery(attachment.url);
  const href = readUrl ?? (isError ? attachment.url : undefined);
  const isImage = attachment.mimeType.startsWith("image/");

  return (
    <a
      href={href}
      aria-disabled={!href}
      target="_blank"
      rel="noreferrer"
      title={attachment.name}
      className={cn(
        "flex w-28 flex-col gap-1 rounded-lg border p-1.5 text-left transition-colors hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none",
        isMine ? "bg-accent" : "bg-card",
      )}
    >
      {isImage && href ? (
        <img
          src={href}
          alt={attachment.name}
          loading="lazy"
          className="h-20 w-full rounded-md bg-muted object-cover"
        />
      ) : (
        <span className="flex h-20 w-full items-center justify-center rounded-md bg-muted text-muted-foreground">
          <FileText className="size-8" aria-hidden />
        </span>
      )}
      <span className="truncate text-xs text-muted-foreground">
        {attachment.name}
      </span>
    </a>
  );
}
