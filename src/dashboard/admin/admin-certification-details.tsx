import { CertificationCard } from "@/components/admin-certification/certification-card";
import { QueryState } from "@/components/shared/query-state";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetProviderCertificationsQuery } from "@/redux/apis/admin.api";
import { PATHS } from "@/routes/paths";
import { ArrowLeft } from "lucide-react";
import { Link, useParams } from "react-router";

/** All of a provider's certifications, each accepted or rejected on its own. */
export default function AdminCertificationDetailsPage() {
  const { providerId = "" } = useParams();
  const { data, isLoading, isError, refetch } =
    useGetProviderCertificationsQuery(providerId, {
      skip: !providerId,
      refetchOnMountOrArgChange: true,
    });
  const certifications = data ?? [];
  const providerName = certifications[0]?.providerName;

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex items-center gap-3">
        <Button asChild variant="outline" size="icon-sm" className="shrink-0">
          <Link
            to={PATHS.adminCertification}
            aria-label="Back to certifications"
          >
            <ArrowLeft />
          </Link>
        </Button>
        <h1 className="min-w-0 text-xl font-bold text-foreground sm:text-2xl">
          Certification Details
          {providerName && (
            <span className="font-medium text-muted-foreground">
              {" "}
              — {providerName}
            </span>
          )}
        </h1>
      </div>

      <QueryState
        isLoading={isLoading}
        isError={isError || !providerId}
        isEmpty={certifications.length === 0}
        onRetry={refetch}
        loading={
          <div className="space-y-4" aria-busy="true">
            {Array.from({ length: 2 }, (_, index) => (
              <Skeleton key={index} className="h-72 rounded-xl" />
            ))}
          </div>
        }
        errorMessage="We couldn't load this provider's certifications."
        emptyMessage="No certifications found for this provider."
        className="rounded-xl border bg-card"
      >
        <div className="space-y-4">
          {certifications.map((certification) => (
            <CertificationCard
              key={certification.id}
              certificationId={certification.id}
            />
          ))}
        </div>
      </QueryState>
    </div>
  );
}
