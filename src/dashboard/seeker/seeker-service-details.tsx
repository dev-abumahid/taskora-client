import { DetailsBackButton } from "@/components/provider-feed-details/details-back-button";
import { ServiceDetailsContent } from "@/components/seeker-service-details/service-details-content";
import { ServiceDetailsSkeleton } from "@/components/seeker-service-details/service-details-skeleton";
import { QueryState } from "@/components/shared/query-state";
import { useGetServiceDetailQuery } from "@/redux/apis/seeker.api";
import { PATHS } from "@/routes/paths";
import { skipToken } from "@reduxjs/toolkit/query";
import { useNavigate, useParams } from "react-router";

/** One of the seeker's services, with the actions for its stage. */
export default function SeekerServiceDetailsPage() {
  const { jobId } = useParams<{ jobId: string }>();
  const navigate = useNavigate();
  const { data, isLoading, isError, error, refetch } = useGetServiceDetailQuery(
    jobId ?? skipToken,
  );
  const notFound = isError && "status" in error && error.status === 404;
  const service = data?.data;

  const backToList = () =>
    navigate(PATHS.seekerRequestedServices, { replace: true });

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div className="flex items-center gap-3">
        <DetailsBackButton fallback={PATHS.seekerRequestedServices} />
        <h1 className="text-2xl font-bold text-foreground">Service Details</h1>
      </div>
      <QueryState
        isLoading={isLoading}
        isError={isError && !notFound}
        isEmpty={!service}
        onRetry={refetch}
        loading={<ServiceDetailsSkeleton />}
        errorMessage="Failed to load this service."
        emptyMessage="Service not found."
      >
        {service && (
          <ServiceDetailsContent service={service} onClosed={backToList} />
        )}
      </QueryState>
    </div>
  );
}
