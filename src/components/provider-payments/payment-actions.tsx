import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { ChevronRight, Download, Eye } from "lucide-react";
import { Link } from "react-router";

/** View / download the invoice of a paid job; disabled without one. */
export function PaymentInvoiceActions({
  invoiceUrl,
}: {
  invoiceUrl?: string | null;
}) {
  if (!invoiceUrl) {
    return (
      <div className="flex gap-2">
        <Button
          variant="outline"
          size="icon-sm"
          disabled
          aria-label="No invoice to view"
        >
          <Eye />
        </Button>
        <Button
          variant="outline"
          size="icon-sm"
          disabled
          aria-label="No invoice to download"
        >
          <Download />
        </Button>
      </div>
    );
  }
  return (
    <div className="flex gap-2">
      <Button asChild variant="outline" size="icon-sm">
        <a
          href={invoiceUrl}
          target="_blank"
          rel="noreferrer"
          aria-label="View invoice"
        >
          <Eye />
        </a>
      </Button>
      <Button asChild variant="outline" size="icon-sm">
        <a
          href={invoiceUrl}
          target="_blank"
          rel="noreferrer"
          download
          aria-label="Download invoice"
        >
          <Download />
        </a>
      </Button>
    </div>
  );
}

/** Opens the job a payment belongs to. */
export function PaymentJobLink({
  jobId,
  jobTitle,
}: {
  jobId: string;
  jobTitle: string;
}) {
  return (
    <Button asChild variant="outline" size="sm" className="gap-0.5 px-3">
      <Link
        to={PATHS.providerFeedDetails(jobId)}
        aria-label={`View ${jobTitle}`}
      >
        View
        <ChevronRight />
      </Link>
    </Button>
  );
}
