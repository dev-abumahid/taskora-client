import { DUMMY_PROVIDER_REPORTS } from "@/components/provider-reports/report-constants";
import { ReportTable } from "@/components/provider-reports/report-table";
import { SubmitReportModal } from "@/components/provider-reports/submit-report-modal";
import { RequireAuth } from "@/components/shared/require-auth";
import { Button } from "@/components/ui/button";
import { CheckCircle2, Flag, X } from "lucide-react";
import { useState } from "react";

function ProviderReportContent() {
  const [modalOpen, setModalOpen] = useState(false);
  const [successMessage, setSuccessMessage] = useState<string | null>(null);

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <h1 className="text-2xl font-bold text-foreground">Reports</h1>
        <Button type="button" onClick={() => setModalOpen(true)}>
          <Flag className="size-4" aria-hidden />
          Submit Report
        </Button>
      </div>

      {successMessage && (
        <div
          role="status"
          className="flex items-center justify-between gap-3 rounded-xl border border-success/40 bg-success/10 px-4 py-3 text-sm font-medium text-success"
        >
          <div className="flex items-center gap-2">
            <CheckCircle2 className="size-4 shrink-0" aria-hidden />
            <span>{successMessage}</span>
          </div>
          <Button
            type="button"
            variant="ghost"
            size="icon-xs"
            onClick={() => setSuccessMessage(null)}
            aria-label="Dismiss notification"
            className="text-success hover:bg-success/15 hover:text-success"
          >
            <X className="size-4" aria-hidden />
          </Button>
        </div>
      )}

      <ReportTable reports={DUMMY_PROVIDER_REPORTS} />

      <SubmitReportModal
        open={modalOpen}
        onOpenChange={setModalOpen}
        isFromSeekerSide={false}
        onSubmitted={(message) => setSuccessMessage(message)}
      />
    </div>
  );
}

/** Provider Reports page with dummy history table and Submit Report modal from old_flutter report_page.dart. */
export default function ProviderReportPage() {
  return (
    <RequireAuth>
      <ProviderReportContent />
    </RequireAuth>
  );
}
