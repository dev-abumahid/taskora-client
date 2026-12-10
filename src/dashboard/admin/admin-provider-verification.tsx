import { ReviewTabs } from "@/components/admin-verification/review-tabs";
import { VERIFICATION_TABS } from "@/components/admin-verification/verification-filters";
import { VerificationSubmissionList } from "@/components/admin-verification/verification-submission-list";

/** Providers' verification submissions: Pending / Approved / Rejected, by month. */
export default function AdminProviderVerificationPage() {
  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div>
        <h1 className="text-2xl font-bold text-foreground">Verification</h1>
        <p className="text-sm text-muted-foreground">
          Review providers' identity and work-right submissions.
        </p>
      </div>

      <ReviewTabs
        tabs={VERIFICATION_TABS}
        renderTab={(status, month) => (
          <VerificationSubmissionList status={status} month={month} />
        )}
      />
    </div>
  );
}
