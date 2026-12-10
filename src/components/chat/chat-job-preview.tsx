import { formatCurrency } from "@/lib/format";
import type { T_chat_job_preview } from "@/types/chat";
import { cn } from "cn";

type ChatJobPreviewProps = {
  job: T_chat_job_preview;
  isMine: boolean;
};

/** The job a conversation started from, shown on top of a message. */
export function ChatJobPreview({ job, isMine }: ChatJobPreviewProps) {
  const details = [
    job.categoryName,
    formatCurrency(job.budgetPrice, "AUD"),
    job.locationText,
  ].filter(Boolean);

  return (
    <div
      className={cn(
        "mb-2 rounded-lg border p-2.5",
        isMine
          ? "border-primary-foreground/25 bg-primary-foreground/10"
          : "bg-card",
      )}
    >
      <p className="text-sm font-semibold">{job.title}</p>
      <p
        className={cn(
          "text-xs",
          isMine ? "text-primary-foreground/80" : "text-muted-foreground",
        )}
      >
        {details.join(" • ")}
      </p>
    </div>
  );
}
