import { getApiErrorMessage } from "@/lib/api-error";
import { useSendChatMessageMutation } from "@/redux/apis/chat.api";
import { useUploadFilesMutation } from "@/redux/apis/storage.api";
import type { T_chat_ref } from "@/types/chat";
import type { FetchBaseQueryError } from "@reduxjs/toolkit/query";
import { useState } from "react";
import { chatKindConfig } from "./chat-kinds";

/** Uploads the files (if any), then sends the message. */
export function useSendChatMessage(room: T_chat_ref) {
  const [uploadFiles, uploadState] = useUploadFilesMutation();
  const [sendMessage, sendState] = useSendChatMessageMutation();
  const [error, setError] = useState<string | null>(null);

  const send = async (body: string, files: File[]) => {
    setError(null);
    try {
      const attachments =
        files.length > 0
          ? await uploadFiles({
              files,
              folder: chatKindConfig(room.kind).uploadFolder,
            }).unwrap()
          : [];
      await sendMessage({ ...room, body, attachments }).unwrap();
      return true;
    } catch (caught) {
      setError(
        getApiErrorMessage(
          caught as FetchBaseQueryError,
          "Something went wrong",
        ),
      );
      return false;
    }
  };

  return {
    send,
    error,
    isSending: uploadState.isLoading || sendState.isLoading,
  };
}
