import { Button } from "@/components/ui/button";
import { useGetReadUrlQuery } from "@/redux/apis/storage.api";
import type { T_verification_file } from "@/types/admin";
import { ExternalLink, FileText, Loader2 } from "lucide-react";

/** An attached document; opens a short-lived read URL in a new tab. */
export function VerificationDocument({ file }: { file: T_verification_file }) {
  const {
    data: readUrl,
    isFetching,
    isError,
  } = useGetReadUrlQuery(file.fileUrl);
  const title = file.label
    ? `Document Attached: ${file.label}`
    : "Document Attached";

  return (
    <li className="flex flex-wrap items-center gap-3 rounded-lg border bg-muted/40 p-3 sm:flex-nowrap">
      <div className="rounded-lg border bg-card p-2">
        <FileText className="size-5 text-destructive" aria-hidden />
      </div>
      <div className="min-w-0 flex-1">
        <p className="truncate text-sm font-semibold text-foreground">
          {title}
        </p>
        <p className="text-xs text-muted-foreground">
          {isError ? "Couldn't prepare the file link" : "File Uploaded"}
        </p>
      </div>
      {isFetching || !readUrl ? (
        <Button type="button" variant="secondary" size="sm" disabled>
          {isFetching && <Loader2 className="animate-spin" aria-hidden />}
          View
        </Button>
      ) : (
        <Button asChild variant="secondary" size="sm">
          <a href={readUrl} target="_blank" rel="noopener noreferrer">
            View
            <ExternalLink aria-hidden />
            <span className="sr-only">{title} (opens in a new tab)</span>
          </a>
        </Button>
      )}
    </li>
  );
}
