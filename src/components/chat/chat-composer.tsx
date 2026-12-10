import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import type { T_chat_ref } from "@/types/chat";
import {
  CircleAlert,
  LoaderCircle,
  Paperclip,
  SendHorizontal,
} from "lucide-react";
import { useRef } from "react";
import { useForm, useWatch } from "react-hook-form";
import { ChatAttachmentChips } from "./chat-attachment-chips";
import { ACCEPTED_FILES, MAX_ATTACHMENTS } from "./chat-kinds";
import { useSendChatMessage } from "./use-send-chat-message";

type ChatComposerProps = {
  room: T_chat_ref;
};

type ComposerValues = {
  body: string;
  files: File[];
};

/** Message input with file attachments; Enter sends. */
export function ChatComposer({ room }: ChatComposerProps) {
  const fileInput = useRef<HTMLInputElement>(null);
  const { send, error, isSending } = useSendChatMessage(room);
  const { register, handleSubmit, setValue, reset, control } =
    useForm<ComposerValues>({ defaultValues: { body: "", files: [] } });
  const body = useWatch({ control, name: "body" });
  const files = useWatch({ control, name: "files" });
  const canSend = (body.trim() !== "" || files.length > 0) && !isSending;

  const addFiles = (picked: FileList | null) => {
    const next = [...files];
    for (const file of Array.from(picked ?? [])) {
      const duplicate = next.some(
        (existing) =>
          existing.name === file.name && existing.size === file.size,
      );
      if (!duplicate && next.length < MAX_ATTACHMENTS) next.push(file);
    }
    setValue("files", next);
    if (fileInput.current) fileInput.current.value = "";
  };

  const onSubmit = handleSubmit(async (values) => {
    if (!canSend) return;
    const sent = await send(values.body.trim(), values.files);
    if (sent) reset();
  });

  return (
    <form onSubmit={onSubmit} className="flex flex-col gap-2 border-t p-3">
      <ChatAttachmentChips
        files={files}
        onRemove={(index) =>
          setValue(
            "files",
            files.filter((_, fileIndex) => fileIndex !== index),
          )
        }
      />
      {error && (
        <p
          role="alert"
          className="flex items-center gap-1.5 text-xs text-destructive"
        >
          <CircleAlert className="size-3.5 shrink-0" aria-hidden />
          {error}
        </p>
      )}
      <div className="flex items-center gap-2">
        <input
          ref={fileInput}
          type="file"
          multiple
          accept={ACCEPTED_FILES}
          className="sr-only"
          tabIndex={-1}
          aria-hidden
          onChange={(event) => addFiles(event.target.files)}
        />
        <Button
          type="button"
          variant="ghost"
          size="icon"
          onClick={() => fileInput.current?.click()}
          disabled={isSending || files.length >= MAX_ATTACHMENTS}
          aria-label="Attach files"
        >
          <Paperclip />
        </Button>
        <Input
          placeholder="Your message"
          aria-label="Your message"
          autoComplete="off"
          className="h-11 flex-1 rounded-xl"
          {...register("body")}
        />
        <Button
          type="submit"
          size="icon-lg"
          disabled={!canSend}
          aria-label="Send message"
          className="rounded-xl"
        >
          {isSending ? (
            <LoaderCircle className="animate-spin" />
          ) : (
            <SendHorizontal />
          )}
        </Button>
      </div>
    </form>
  );
}
