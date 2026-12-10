import { UserDetailItem } from "@/components/admin-users/user-detail-item";
import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetCertificationDetailsQuery } from "@/redux/apis/admin.api";
import type { T_certification_details } from "@/types/admin";
import { RotateCw } from "lucide-react";
import { CertificationActions } from "./certification-actions";

/** One certification's licence details, with review actions while pending. */
export function CertificationCard({
  certificationId,
}: {
  certificationId: string;
}) {
  const { data, isLoading, isError, refetch } =
    useGetCertificationDetailsQuery(certificationId);

  return (
    <section className="rounded-xl border bg-card p-4 shadow-xs sm:p-6">
      {isLoading ? (
        <div className="grid gap-3 sm:grid-cols-2" aria-busy="true">
          {Array.from({ length: 4 }, (_, index) => (
            <Skeleton key={index} className="h-16 rounded-lg" />
          ))}
        </div>
      ) : isError || !data ? (
        <div role="alert" className="flex flex-wrap items-center gap-3 text-sm">
          <p className="text-destructive">Failed to load this certification.</p>
          <Button variant="outline" size="sm" onClick={refetch}>
            <RotateCw data-icon="inline-start" />
            Retry
          </Button>
        </div>
      ) : (
        <CertificationDetails details={data} />
      )}
    </section>
  );
}

function CertificationDetails({
  details,
}: {
  details: T_certification_details;
}) {
  const isPending = details.status === "pending";

  return (
    <div className="space-y-5">
      <dl className="grid gap-3 sm:grid-cols-2">
        <UserDetailItem label="Certification / License Name">
          {details.name || "-"}
        </UserDetailItem>
        <UserDetailItem label="License Number">
          {details.licenseNumber || "-"}
        </UserDetailItem>
        <div className="sm:col-span-2">
          <UserDetailItem label="License Type">
            {details.licenseType || "-"}
          </UserDetailItem>
        </div>
      </dl>

      <div className="space-y-2">
        <h3 className="text-sm font-semibold text-foreground">Issued from</h3>
        <dl className="grid gap-3 sm:grid-cols-2">
          <UserDetailItem label="State">{details.state || "-"}</UserDetailItem>
          <UserDetailItem label="Postal Code">
            {details.postcode || "-"}
          </UserDetailItem>
        </dl>
      </div>

      {isPending ? (
        <CertificationActions certificationId={details.id} />
      ) : (
        <div className="flex justify-end">
          <UserStatusBadge status={details.status} />
        </div>
      )}
    </div>
  );
}
