import { CertificationList } from "@/components/admin-certification/certification-list";
import { CERTIFICATION_TABS } from "@/components/admin-certification/certification-tabs";
import { ReviewTabs } from "@/components/admin-verification/review-tabs";

/** Providers' certifications: Pending / Accepted / Rejected, by month. */
export default function AdminCertificationManagementPage() {
  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div>
        <h1 className="text-2xl font-bold text-foreground">Certification</h1>
        <p className="text-sm text-muted-foreground">
          Review providers' licences and trade certifications.
        </p>
      </div>

      <ReviewTabs
        tabs={CERTIFICATION_TABS}
        renderTab={(status, month) => (
          <CertificationList status={status} month={month} />
        )}
      />
    </div>
  );
}
