import { JobDetailLink } from "@/components/provider-jobs/job-detail-link";
import { JobSummary } from "@/components/provider-jobs/job-summary";
import type { T_my_service } from "@/types/provider";
import { ServiceStatusAction } from "./service-status-action";
import { NEXT_STATUS } from "./service-tabs";

type ServiceCardProps = {
  service: T_my_service;
};

/**
 * A job the provider was hired for, with its next step ("Mark as …") when
 * there is one. On phones the card itself opens the job.
 */
export function ServiceCard({ service }: ServiceCardProps) {
  const next = NEXT_STATUS[service.status.toLowerCase()];

  return (
    <article className="relative flex flex-col gap-4 rounded-xl border bg-card p-4 shadow-sm sm:p-5">
      <JobSummary
        jobId={service.id}
        title={service.title}
        status={service.status}
        date={service.createdAt}
        locationText={service.locationText}
        price={service.price}
        categoryName={service.categoryName}
        description={service.description}
      />
      <div
        className={
          next
            ? "flex flex-col gap-3 border-t pt-4 sm:flex-row sm:items-start sm:justify-end"
            : "hidden justify-end sm:flex"
        }
      >
        {next && (
          <ServiceStatusAction
            jobId={service.id}
            nextStatus={next.status}
            label={next.label}
          />
        )}
        <JobDetailLink
          jobId={service.id}
          jobTitle={service.title}
          className="hidden sm:inline-flex"
        />
      </div>
    </article>
  );
}
