import { VerificationStepCard } from "@/components/admin-verification/verification-step-card";
import { QueryState } from "@/components/shared/query-state";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetVerificationDetailsQuery } from "@/redux/apis/admin.api";
import { PATHS } from "@/routes/paths";
import { ArrowLeft } from "lucide-react";
import { Link, useParams } from "react-router";

/** A provider's verification steps, each approved or rejected on its own. */
export default function AdminProviderVerificationDetailsPage() {
  const { providerId = "" } = useParams();
  const { data, isLoading, isError, refetch } = useGetVerificationDetailsQuery(
    providerId,
    { skip: !providerId, refetchOnMountOrArgChange: true },
  );

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex flex-wrap items-center gap-3">
        <Button asChild variant="outline" size="icon-sm">
          <Link to={PATHS.adminVerification} aria-label="Back to verifications">
            <ArrowLeft />
          </Link>
        </Button>
        <h1 className="text-2xl font-bold text-foreground">
          Verification Details
        </h1>
      </div>

      <QueryState
        isLoading={isLoading}
        isError={isError || !providerId}
        isEmpty={!data}
        onRetry={refetch}
        loading={
          <div className="space-y-4" aria-busy="true">
            <Skeleton className="h-20 w-48 rounded-xl" />
            {Array.from({ length: 3 }, (_, index) => (
              <Skeleton key={index} className="h-48 rounded-xl" />
            ))}
          </div>
        }
        errorMessage="We couldn't load this verification."
        emptyMessage="Verification case not found."
        className="rounded-xl border bg-card"
      >
        {data && (
          <>
            {data.steps.length === 0 ? (
              <p className="rounded-xl border bg-card p-8 text-center text-sm text-muted-foreground">
                No verification steps submitted yet.
              </p>
            ) : (
              <div className="space-y-4">
                {data.steps.map((step) => (
                  <VerificationStepCard
                    key={step.id}
                    step={step}
                    providerId={providerId}
                  />
                ))}
              </div>
            )}
          </>
        )}
      </QueryState>
    </div>
  );
}
