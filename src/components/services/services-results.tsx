import { QueryState } from "@/components/shared/query-state";
import { TaskCard } from "@/components/shared/task-card";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { useTaskLink } from "@/hooks/use-task-link";
import { useGetAllPublicJobQuery } from "@/redux/apis/job.api";
import type { T_job_query } from "@/types/service";
import { ChevronRight, LoaderCircle } from "lucide-react";
import { useState } from "react";

export const PAGE_SIZE = 9;

const GRID_CLASS = "grid gap-4 sm:grid-cols-2 lg:grid-cols-3";

type ServicesResultsProps = {
  query: T_job_query;
};

/** Grid of matching public tasks with a "View More" button that loads 9 more. */
export function ServicesResults({ query }: ServicesResultsProps) {
  const [limit, setLimit] = useState(PAGE_SIZE);
  const { data, isLoading, isFetching, isError, refetch } =
    useGetAllPublicJobQuery({ ...query, page: 1, limit });
  const getTaskLink = useTaskLink();

  const jobs = data?.data?.items ?? [];
  const total = data?.data?.total ?? jobs.length;
  const hasMore = jobs.length < total;

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError}
      isEmpty={jobs.length === 0}
      onRetry={refetch}
      loading={
        <div className={GRID_CLASS} aria-busy="true">
          {Array.from({ length: PAGE_SIZE }, (_, index) => (
            <Skeleton key={index} className="h-50 rounded-2xl" />
          ))}
        </div>
      }
      errorMessage="Failed to load services"
      emptyMessage="No services match your filters."
    >
      <p className="text-sm text-muted-foreground" aria-live="polite">
        Showing {jobs.length} of {total} services
      </p>
      <ul className={GRID_CLASS}>
        {jobs.map((job) => (
          <li key={job.id}>
            <TaskCard job={job} to={getTaskLink(job.id)} />
          </li>
        ))}
      </ul>
      {hasMore && (
        <Button
          variant="outline"
          onClick={() => setLimit((current) => current + PAGE_SIZE)}
          disabled={isFetching}
          className="h-11 w-full self-center rounded-full px-8 font-semibold sm:w-auto"
        >
          View More
          {isFetching ? (
            <LoaderCircle data-icon="inline-end" className="animate-spin" />
          ) : (
            <ChevronRight data-icon="inline-end" />
          )}
        </Button>
      )}
    </QueryState>
  );
}
