import { Button } from "@/components/ui/button";
import { getApiErrorMessage } from "@/lib/api-error";
import { downloadBase64 } from "@/lib/download";
import { useExportChatPdfMutation } from "@/redux/apis/chat.api";
import { Download, LoaderCircle } from "lucide-react";

/** Downloads the warning conversation of a report as a PDF. */
export function ExportWarningChatButton({ threadId }: { threadId: string }) {
  const [exportPdf, { isLoading, error }] = useExportChatPdfMutation();

  const download = async () => {
    const result = await exportPdf({
      kind: "warning",
      id: threadId,
      admin: true,
    });
    if (result.data) {
      downloadBase64(
        result.data,
        `warning_thread_${threadId}.pdf`,
        "application/pdf",
      );
    }
  };

  return (
    <div className="flex flex-col items-start gap-1">
      <Button
        type="button"
        variant="link"
        size="sm"
        className="h-auto px-0"
        disabled={isLoading}
        onClick={() => void download()}
      >
        {isLoading ? (
          <LoaderCircle className="animate-spin" aria-hidden />
        ) : (
          <Download aria-hidden />
        )}
        Download
      </Button>
      {error && (
        <p role="alert" className="text-xs text-destructive">
          {getApiErrorMessage(error, "Something went wrong")}
        </p>
      )}
    </div>
  );
}
