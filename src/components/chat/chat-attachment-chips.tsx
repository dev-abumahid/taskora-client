import { Button } from "@/components/ui/button";
import { FileText, ImageIcon, X } from "lucide-react";

type ChatAttachmentChipsProps = {
  files: File[];
  onRemove: (index: number) => void;
};

/** Files picked for the next message, each removable. */
export function ChatAttachmentChips({
  files,
  onRemove,
}: ChatAttachmentChipsProps) {
  if (files.length === 0) return null;
  return (
    <ul className="flex flex-wrap gap-2" aria-label="Attachments">
      {files.map((file, index) => (
        <li
          key={file.name + file.size}
          className="flex max-w-48 items-center gap-1.5 rounded-lg border bg-muted py-1 pr-1 pl-2 text-xs"
        >
          {file.type.startsWith("image/") ? (
            <ImageIcon
              className="size-3.5 shrink-0 text-muted-foreground"
              aria-hidden
            />
          ) : (
            <FileText
              className="size-3.5 shrink-0 text-muted-foreground"
              aria-hidden
            />
          )}
          <span className="truncate">{file.name}</span>
          <Button
            type="button"
            variant="ghost"
            size="icon-xs"
            onClick={() => onRemove(index)}
            aria-label={`Remove ${file.name}`}
          >
            <X />
          </Button>
        </li>
      ))}
    </ul>
  );
}
