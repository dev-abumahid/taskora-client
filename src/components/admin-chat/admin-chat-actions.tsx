import { Button } from "@/components/ui/button";
import { getApiErrorMessage } from "@/lib/api-error";
import { downloadBase64 } from "@/lib/download";
import {
  useCloseWarningThreadMutation,
  useExportChatPdfMutation,
  useGetChatPeerQuery,
} from "@/redux/apis/chat.api";
import type { T_chat_ref } from "@/types/chat";
import { Download, LoaderCircle, X } from "lucide-react";

const FILE_PREFIX = { warning: "warning_thread", support: "support_ticket" };

/** "Mark as close" (open warning threads) and "Export" as PDF. */
export function AdminChatActions({ room }: { room: T_chat_ref }) {
  const { data: peer } = useGetChatPeerQuery(room);
  const [closeThread, closeState] = useCloseWarningThreadMutation();
  const [exportPdf, exportState] = useExportChatPdfMutation();
  const canClose = room.kind === "warning" && peer && !peer.isClosed;
  const error = closeState.error ?? exportState.error;

  const onExport = async () => {
    const result = await exportPdf(room);
    if (result.data) {
      const prefix =
        room.kind === "warning" ? FILE_PREFIX.warning : FILE_PREFIX.support;
      downloadBase64(
        result.data,
        `${prefix}_${room.id}.pdf`,
        "application/pdf",
      );
    }
  };

  return (
    <>
      {error && (
        <p role="alert" className="w-full text-xs text-destructive sm:w-auto">
          {getApiErrorMessage(error, "Something went wrong")}
        </p>
      )}
      {canClose && (
        <Button
          type="button"
          variant="outline"
          size="sm"
          disabled={closeState.isLoading}
          onClick={() => void closeThread(room.id)}
        >
          {closeState.isLoading ? (
            <LoaderCircle className="animate-spin" aria-hidden />
          ) : (
            <X aria-hidden />
          )}
          Mark as close
        </Button>
      )}
      <Button
        type="button"
        size="sm"
        disabled={exportState.isLoading}
        onClick={() => void onExport()}
      >
        {exportState.isLoading ? (
          <LoaderCircle className="animate-spin" aria-hidden />
        ) : (
          <Download aria-hidden />
        )}
        Export
      </Button>
    </>
  );
}
