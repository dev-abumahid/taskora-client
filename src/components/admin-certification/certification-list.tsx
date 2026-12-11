import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetCertificationsQuery } from "@/redux/apis/admin.api";
import type { T_certification_status } from "@/types/admin";
import { CertificationItem } from "./certification-item";

type CertificationListProps = {
  status: T_certification_status;
  month?: number;
};

/** Certifications under one status tab, optionally for one month. */
export function CertificationList({ status, month }: CertificationListProps) {
  const { data, isFetching, isError, refetch } = useGetCertificationsQuery({
    status,
    month,
  });
  const certifications = data ?? [];

  return (
    <QueryState
      isLoading={isFetching}
      isError={isError}
      isEmpty={certifications.length === 0}
      onRetry={refetch}
      loading={
        <div className="space-y-3" aria-busy="true">
          {Array.from({ length: 5 }, (_, index) => (
            <Skeleton key={index} className="h-20 rounded-xl" />
          ))}
        </div>
      }
      errorMessage="We couldn't load the certifications."
      emptyMessage="No certifications found."
      className="rounded-xl border bg-card"
    >
      <ul className="space-y-3">
        {certifications.map((certification) => (
          // One row per provider; list items carry no certification id.
          <li key={certification.providerId}>
            <CertificationItem certification={certification} status={status} />
          </li>
        ))}
      </ul>
    </QueryState>
  );
}
